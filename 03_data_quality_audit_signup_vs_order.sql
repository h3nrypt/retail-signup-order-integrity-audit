-- ============================================================
-- DATA QUALITY AUDIT: signup_date vs. first order_date
-- See docs/01-data-quality-audit.md for full findings.
-- Result: 363 of 1,149 customers with orders (31.59%) fail this check.
-- ============================================================

SELECT
    c.customer_id,
    c.signup_date,
    MIN(o.order_date) AS first_order_date,
    DATEDIFF(MIN(o.order_date), c.signup_date) AS days_before_signup
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.signup_date
HAVING DATEDIFF(MIN(o.order_date), c.signup_date) < 0
ORDER BY days_before_signup ASC;
