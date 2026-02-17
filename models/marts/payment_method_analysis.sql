
WITH payments AS (
    SELECT * FROM {{ ref("stg_payments")}}
),
payment_summary AS (
    SELECT
        payment_method,
        COUNT(*) AS payment_count,
        SUM(amount) AS total_amount,
        AVG(amount) AS avg_amount
    FROM payments
    GROUP BY 1
),
totals AS (
    SELECT
        SUM(payment_count) AS total_payments,
        SUM(total_amount) AS grand_total
    FROM payment_summary
),
final AS (
    SELECT
        ps.payment_method,
        ps.payment_count,
        {{ calculate_percentage('ps.payment_count','t.total_payments')}} AS pct_of_payments,
        ROUND(ps.total_amount) AS total_amount,
        {{ calculate_percentage('ps.total_amount', 't.grand_total') }} AS pct_of_revenue,
        ROUND(ps.avg_amount) AS avg_amount
    FROM payment_summary ps
    CROSS JOIN totals t
    ORDER BY ps.total_amount DESC
)

SELECT * FROM final