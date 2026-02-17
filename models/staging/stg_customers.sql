-- Staging model for customers
-- cleans and standardizes raw customer data

WITH source AS (
    SELECT * FROM raw_data.raw_customers
),

renamed AS (
    SELECT customer_id,
        first_name,
        last_name,
        first_name || ' ' || last_name AS full_name,
        email,
        signup_date
    FROM source
)

SELECT * FROM renamed