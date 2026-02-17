-- Customer dimension table with lifetime metrics
-- Combines customer info with their order history and payment totals

WITH customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

payments AS (
    SELECT * FROM {{ ref('stg_payments') }}
),

customer_orders AS (
    SELECT
        customers.customer_id,
        customers.first_name,
        customers.last_name,
        customers.full_name,
        customers.email,
        customers.signup_date,

        -- Order metrics
        MIN(orders.order_date) AS first_order_date,
        MAX(orders.order_date) AS most_recent_order_date,
        COUNT(orders.order_id) AS total_orders,
        COUNT(CASE WHEN orders.is_completed THEN 1 END) AS completed_orders,

        -- Payment metrics
        COALESCE(SUM(payments.amount), 0) AS lifetime_value,
        COALESCE(AVG(payments.amount), 0) AS average_order_value

    FROM customers
    LEFT JOIN orders ON customers.customer_id = orders.customer_id
    LEFT JOIN payments ON orders.order_id = payments.order_id
    GROUP BY 1, 2, 3, 4, 5, 6
),

final AS (
    SELECT
        customer_id,
        first_name,
        last_name,
        full_name,
        email,
        signup_date,
        first_order_date,
        most_recent_order_date,

        -- Calculate days since signup and first order
        CURRENT_DATE - signup_date AS days_since_signup,
        CASE
            WHEN first_order_date IS NOT NULL
            THEN CURRENT_DATE - most_recent_order_date
        END AS days_since_last_order,

        total_orders,
        completed_orders,
        ROUND(lifetime_value, 2) AS lifetime_value,
        ROUND(average_order_value, 2) AS average_order_value,

        -- Customer segmentation
        CASE
            WHEN total_orders = 0 THEN 'No Orders'
            WHEN total_orders = 1 THEN 'One-Time'
            WHEN total_orders BETWEEN 2 AND 5 THEN 'Regular'
            WHEN total_orders > 5 THEN 'VIP'
        END AS customer_segment

    FROM customer_orders
)

SELECT * FROM final