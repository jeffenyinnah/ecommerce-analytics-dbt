-- Create schema for raw data
CREATE SCHEMA IF NOT EXISTS raw_data;

-- Create raw_customers table
DROP TABLE IF EXISTS raw_data.raw_customers CASCADE;

CREATE TABLE raw_data.raw_customers (
    customer_id INTEGER PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    signup_date DATE
);

-- Insert sample customers
INSERT INTO raw_data.raw_customers (customer_id, first_name, last_name, email, signup_date)
SELECT
    id,
    CASE (random() * 9)::int
        WHEN 0 THEN 'John'
        WHEN 1 THEN 'Jane'
        WHEN 2 THEN 'Michael'
        WHEN 3 THEN 'Sarah'
        WHEN 4 THEN 'David'
        WHEN 5 THEN 'Emma'
        WHEN 6 THEN 'James'
        WHEN 7 THEN 'Emily'
        WHEN 8 THEN 'Robert'
        ELSE 'Lisa'
    END,
    CASE (random() * 9)::int
        WHEN 0 THEN 'Smith'
        WHEN 1 THEN 'Johnson'
        WHEN 2 THEN 'Williams'
        WHEN 3 THEN 'Brown'
        WHEN 4 THEN 'Jones'
        WHEN 5 THEN 'Garcia'
        WHEN 6 THEN 'Miller'
        WHEN 7 THEN 'Davis'
        WHEN 8 THEN 'Rodriguez'
        ELSE 'Martinez'
    END,
    'customer' || id || '@email.com',
    DATE '2022-01-01' + (random() * 730)::int
FROM generate_series(1, 1000) AS id;

------------------------------------------------------------

-- Create raw_orders table
DROP TABLE IF EXISTS raw_data.raw_orders CASCADE;

CREATE TABLE raw_data.raw_orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    order_date DATE,
    status VARCHAR(20)
);

-- Insert sample orders (multiple orders per customer)
INSERT INTO raw_data.raw_orders (order_id, customer_id, order_date, status)
SELECT
    id,
    (random() * 999 + 1)::int,
    DATE '2022-01-01' + (random() * 730)::int,
    CASE (random() * 4)::int
        WHEN 0 THEN 'completed'
        WHEN 1 THEN 'completed'
        WHEN 2 THEN 'completed'
        WHEN 3 THEN 'returned'
        ELSE 'shipped'
    END
FROM generate_series(1, 5000) AS id;

---------------------------------------------------

-- Create raw_payments table
DROP TABLE IF EXISTS raw_data.raw_payments CASCADE;

CREATE TABLE raw_data.raw_payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER,
    payment_method VARCHAR(20),
    amount DECIMAL(10,2),
    payment_date TIMESTAMP
);

-- Insert sample payments
INSERT INTO raw_data.raw_payments (payment_id, order_id, payment_method, amount, payment_date)
SELECT
    ROW_NUMBER() OVER () as payment_id,
    order_id,
    CASE (random() * 3)::int
        WHEN 0 THEN 'credit_card'
        WHEN 1 THEN 'debit_card'
        WHEN 2 THEN 'paypal'
        ELSE 'bank_transfer'
    END,
    (random() * 500 + 10)::decimal(10,2),
    order_date + (random() * INTERVAL '1 day')
FROM raw_data.raw_orders;

------------------------------------------------------------

SELECT 'customers' as table_name, COUNT(*) as row_count FROM raw_data.raw_customers
UNION ALL
SELECT 'orders', COUNT(*) FROM raw_data.raw_orders
UNION ALL
SELECT 'payments', COUNT(*) FROM raw_data.raw_payments;