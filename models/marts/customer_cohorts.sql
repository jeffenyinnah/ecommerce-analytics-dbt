-- Customer cohort analysis by signup month
-- Tracks customer retention and value by cohort

WITH customers AS (
    SELECT * FROM {{ ref('dim_customers') }}
),

cohorts AS (
    SELECT
        DATE_TRUNC('month', signup_date) AS cohort_month,
        COUNT(DISTINCT customer_id) AS customers_in_cohort,
        COUNT(DISTINCT CASE WHEN total_orders > 0 THEN customer_id END) AS customers_with_orders,

        -- Metrics
        SUM(lifetime_value) AS cohort_lifetime_value,
        AVG(lifetime_value) AS avg_customer_value,
        SUM(total_orders) AS total_orders,

        -- Segmentation
        COUNT(DISTINCT CASE WHEN customer_segment = 'VIP' THEN customer_id END) AS vip_customers,
        COUNT(DISTINCT CASE WHEN customer_segment = 'Regular' THEN customer_id END) AS regular_customers,
        COUNT(DISTINCT CASE WHEN customer_segment = 'One-Time' THEN customer_id END) AS one_time_customers,
        COUNT(DISTINCT CASE WHEN customer_segment = 'No Orders' THEN customer_id END) AS no_order_customers

    FROM customers
    GROUP BY 1
),

final AS (
    SELECT
        cohort_month,
        customers_in_cohort,
        customers_with_orders,
        ROUND(100.0 * customers_with_orders / customers_in_cohort, 2) AS pct_with_orders,

        ROUND(cohort_lifetime_value, 2) AS cohort_lifetime_value,
        ROUND(avg_customer_value, 2) AS avg_customer_value,
        total_orders,
        ROUND(total_orders::NUMERIC / NULLIF(customers_with_orders, 0), 2) AS avg_orders_per_customer,

        vip_customers,
        regular_customers,
        one_time_customers,
        no_order_customers

    FROM cohorts
    ORDER BY cohort_month
)

SELECT * FROM final