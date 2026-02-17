-- Staging model for orders
-- Cleans and standardizes raw order data

WITH source AS (
    SELECT * FROM raw_data.raw_orders
),
renamed AS (
    SELECT order_id, customer_id, order_date,status,
        CASE
            WHEN status = 'completed' THEN TRUE
            ELSE FALSE
        END AS is_completed
    FROM source
)

SELECT * FROM renamed