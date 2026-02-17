-- Order facts table with enriched data
-- Central fact table for order analysis

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),
payments AS (
    SELECT * FROM {{ ref('stg_payments') }}
),
customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

order_payments AS (
    SELECT
        order_id,
        SUM(amount) AS total_amount,
        COUNT(*) AS payment_count,
        -- Get the primary payment method (most common one for this order)
        MODE() WITHIN GROUP (ORDER BY payment_method) AS primary_payment_method
    FROM payments
    GROUP BY 1
),

final AS (
    SELECT
        orders.order_id,
        orders.customer_id,
        customers.full_name AS customer_name,
        customers.email AS customer_email,
        orders.order_date,
        orders.status,

        -- Payment info
        COALESCE(order_payments.total_amount, 0) AS order_amount,
        order_payments.payment_count,
        order_payments.primary_payment_method,

        -- Time-based fields for analytics
        EXTRACT(YEAR FROM orders.order_date) AS order_year,
        EXTRACT(MONTH FROM orders.order_date) AS order_month,
        EXTRACT(DOW FROM orders.order_date) AS order_day_of_week,
        TO_CHAR(orders.order_date, 'Month') AS order_month_name,
        TO_CHAR(orders.order_date, 'Day') AS order_day_name

    FROM orders
    LEFT JOIN order_payments ON orders.order_id = order_payments.order_id
    LEFT JOIN customers ON orders.customer_id = customers.customer_id
)

SELECT * FROM final