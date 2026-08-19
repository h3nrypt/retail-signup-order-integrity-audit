-- ============================================================
-- DATA VERIFICATION
-- Run immediately after load, before any business analysis.
-- ============================================================

-- Row counts — confirm full load, no truncation
SELECT COUNT(*) AS customer_rows FROM customers;   -- expected 1200
SELECT COUNT(*) AS product_rows  FROM products;    -- expected 80
SELECT COUNT(*) AS order_rows    FROM orders;      -- expected 4000

-- Orphan foreign keys — orders referencing a customer_id that doesn't exist
SELECT COUNT(*) AS orphan_customer_fk
FROM orders o LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;                       -- expected 0

-- Orphan foreign keys — orders referencing a product_id that doesn't exist
SELECT COUNT(*) AS orphan_product_fk
FROM orders o LEFT JOIN products p ON o.product_id = p.product_id
WHERE p.product_id IS NULL;                        -- expected 0

-- Duplicate order_id — confirm each order appears exactly once
SELECT
    order_id,
    COUNT(*) AS no_of_rows
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;                                -- expected 0 rows returned

-- ============================================================
-- RESULT: FK integrity and row counts pass clean.
-- The only structural failure found in this dataset is
-- signup_date vs. order_date (see docs/01-data-quality-audit.md).
-- Referential integrity itself is NOT the problem.
-- ============================================================
