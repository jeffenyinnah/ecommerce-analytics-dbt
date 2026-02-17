-- Daily revenue summary - incremental model
-- Only processes new dates on subsequent runs

{{
    config(
        materialized='incremental',
        unique_key='order_date'
    )
}}

WITH orders AS (
    SELECT * FROM {{ ref('fct_orders') }}

    {% if is_incremental() %}
        -- Only get new data on incremental runs
        WHERE order_date > (SELECT MAX(order_date) FROM {{ this }})
    {% endif %}
),
daily_summary AS (
    SELECT
        order_date,
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_id) AS unique_customers,
        SUM(order_amount) AS total_revenue,
        AVG(order_amount) AS avg_order_value,

        -- Payment method breakdown
        SUM(CASE WHEN primary_payment_method = 'credit_card' THEN order_amount ELSE 0 END) AS credit_card_revenue,
        SUM(CASE WHEN primary_payment_method = 'debit_card' THEN order_amount ELSE 0 END) AS debit_card_revenue,
        SUM(CASE WHEN primary_payment_method = 'paypal' THEN order_amount ELSE 0 END) AS paypal_revenue,

        -- Status breakdown
        COUNT(CASE WHEN status = 'completed' THEN 1 END) AS completed_orders,
        COUNT(CASE WHEN status = 'returned' THEN 1 END) AS returned_orders

    FROM orders
    GROUP BY 1
),

final AS (
    SELECT
        order_date,
        total_orders,
        unique_customers,
        ROUND(total_revenue, 2) AS total_revenue,
        ROUND(avg_order_value, 2) AS avg_order_value,
        ROUND(credit_card_revenue, 2) AS credit_card_revenue,
        ROUND(debit_card_revenue, 2) AS debit_card_revenue,
        ROUND(paypal_revenue, 2) AS paypal_revenue,
        completed_orders,
        returned_orders,
        {{ calculate_percentage('returned_orders', 'total_orders') }} AS return_rate
    FROM daily_summary
)

SELECT * FROM final