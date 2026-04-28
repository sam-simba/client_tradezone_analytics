SELECT current_database();

-- Find the top 5 states by number of new customer sign-ups in 2024. For each state, 
-- calculate what percentage of these new customers made at least one purchase within 
-- their first 30 days of signing up.
SELECT state, COUNT(*) AS customer_count
FROM customers
GROUP BY state;

WITH latest_date AS (
	SELECT MAX(signup_date) as latest_date
FROM customers
)
SELECT 
	c.state, AVG(l.latest_date - c.signup_date)::INTEGER AS days_diff, 
FROM customers c, latest_date l
GROUP BY c.state
ORDER BY days_diff;