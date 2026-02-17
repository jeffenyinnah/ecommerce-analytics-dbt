-- Staging model for payments
-- Cleans and standardizes raw payment data

WITH source AS (
    SELECT * FROM raw_data.raw_payments
),
renamed AS (
    SELECT payment_id, order_id, payment_method,ROUND(amount, 2) as amount,payment_date
    FROM source
)

SELECT * FROM renamed
