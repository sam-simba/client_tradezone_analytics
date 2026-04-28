SELECT current_database();

SELECT
COUNT(*) AS id_all,
COUNT(customer_id) AS id_counts,
COUNT(*) - COUNT(customer_id) AS id_nulls
FROM customers;

SELECT 'SELECT ' || 
       string_agg('COUNT(*) - COUNT(' || column_name || ') AS ' || column_name || '_nulls', ', ') || 
       ' FROM ' || table_name || ';'
FROM information_schema.columns
WHERE table_name = 'customers' -- Change this to your table name
GROUP BY table_name;


-- Finding columns with NULL values in customers table
SELECT COUNT(*) - COUNT(signup_date) AS signup_date_nulls, COUNT(*) - COUNT(first_name) AS first_name_nulls, COUNT(*) - COUNT(last_name) AS last_name_nulls, COUNT(*) - COUNT(email) AS email_nulls, COUNT(*) - COUNT(city) AS city_nulls, COUNT(*) - COUNT(state) AS state_nulls, COUNT(*) - COUNT(customer_id) AS customer_id_nulls, COUNT(*) - COUNT(account_status) AS account_status_nulls FROM customers;
-- OUTPUT: email has 16 null values

--Testing before updating
SELECT 
CONCAT_WS(' ', first_name, last_name) AS Name, 
email AS old_email,
CAST(customer_id AS TEXT) || '-email_not_provided@tradezone.com' as new_email
FROM customers
WHERE email IS NULL;

-- Update emails to replace nulls with a "customer_id-no_email_provided@tradezone.com" email
UPDATE customers
SET email= CAST(customer_id AS TEXT) || '-email_not_provided@tradezone.com'
WHERE email IS NULL;

--Confirm the email update
SELECT CONCAT_WS(' ', first_name, last_name) AS Name, 
email
FROM customers 
WHERE email LIKE '%-email_not_provided@tradezone.com';


-- Checking duplicatesin customers using primary key
SELECT
COUNT(*) AS all_rows,
COUNT(DISTINCT(customer_id)) AS unique_rows,
COUNT(*) - COUNT(DISTINCT(customer_id)) AS duplicates
FROM customers;

-- Checking duplicatesin customers using email
SELECT
COUNT(*) AS all_rows,
COUNT(DISTINCT(customer_id)) AS unique_rows,
COUNT(*) - COUNT(DISTINCT(customer_id)) AS duplicates
FROM customers;

-- Checking duplicates in orders using primary key
SELECT
COUNT(*) AS all_rows,
COUNT(DISTINCT(email)) AS unique_rows,
COUNT(*) - COUNT(DISTINCT(email)) AS duplicates
FROM customers;

-- Listing the non-unique rows
WITH duplicate_emails AS (
	SELECT
	email, COUNT(*) AS freq
	FROM customers
	WHERE email IS NOT NULL
	GROUP BY email
	HAVING count(*) > 1
)
SELECT 
	CONCAT_WS(' ', c.first_name, c.last_name) AS name, c.email, d.freq
FROM customers c
INNER JOIN duplicate_emails d
ON c.email = d.email
ORDER BY c.email;

-- Checking duplicates in sellers using primary key
SELECT
COUNT(*) AS all_rows,
COUNT(DISTINCT(seller_id)) AS unique_rows,
COUNT(*) - COUNT(DISTINCT(seller_id)) AS duplicates
FROM sellers;


SELECT city FROM customers;
SELECT city AS original_city, INITCAP(city) AS city FROM customers;

UPDATE customers
SET city = INITCAP(city)
WHERE customer_id IS NOT NULL;

SELECT * FROM orders;
ALTER TABLE orders
ALTER COLUMN order_date TYPE DATE USING order_date::DATE;
ALTER TABLE orders
ALTER COLUMN delivery_date TYPE DATE USING delivery_date::DATE;

-- Get data types for tables for validation
SELECT
	COLUMN_NAME,
	DATA_TYPE,
	IS_NULLABLE,
	CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'customers'
ORDER BY ORDINAL_POSITION ;
	
SELECT
	COLUMN_NAME,
	DATA_TYPE,
	IS_NULLABLE,
	CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'order_items'
ORDER BY ORDINAL_POSITION ;

SELECT
	COLUMN_NAME,
	DATA_TYPE,
	IS_NULLABLE,
	CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'orders'
ORDER BY ORDINAL_POSITION ;

SELECT
	COLUMN_NAME,
	DATA_TYPE,
	IS_NULLABLE,
	CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'payments'
ORDER BY ORDINAL_POSITION;

-- Alter table to change payment date from timestamp to to date type
ALTER TABLE payments
ALTER COLUMN payment_date TYPE DATE USING payment_date::DATE;

-- confirmation
SELECT * FROM payments;

SELECT
	COLUMN_NAME,
	DATA_TYPE,
	IS_NULLABLE,
	CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'products'
ORDER BY ORDINAL_POSITION ;

SELECT
	COLUMN_NAME,
	DATA_TYPE,
	IS_NULLABLE,
	CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'reviews'
ORDER BY ORDINAL_POSITION ;

SELECT
	COLUMN_NAME,
	DATA_TYPE,
	IS_NULLABLE,
	CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'sellers'
ORDER BY ORDINAL_POSITION ;


-- Normalize product categories to upper case
SELECT product_name, category as old_category, INITCAP(category) AS category
FROM PRODUCTS

UPDATE products
SET category = INITCAP(category)
WHERE category IS NOT NULL;


-- Data Validatiion
-- Reviews below 1 and above 5
SELECT rating
FROM reviews
WHERE rating < 1 OR rating > 5;

-- Verifying each order's total_amount matches sum of line items in order_items. 
SELECT quantity, unit_price, line_total, (line_total - (quantity * unit_price)) AS discrepancy
FROM order_items
WHERE ABS(line_total - (quantity * unit_price)) > 0;

