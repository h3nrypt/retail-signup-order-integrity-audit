-- ============================================================
-- BUSINESS QUESTIONS — COMPLETED
-- ============================================================

-- TOTAL REVENUE PER ORDER
SELECT
    o.order_id,
    o.quantity,
    p.price,
    o.quantity * p.price AS total_revenue
FROM orders AS o
JOIN products AS p ON o.product_id = p.product_id;

-- TOP 10 CUSTOMERS BY TOTAL SPEND
SELECT
    o.customer_id,
    SUM(o.quantity * p.price) AS total_spend
FROM orders AS o
JOIN products AS p ON o.product_id = p.product_id
GROUP BY o.customer_id
ORDER BY total_spend DESC
LIMIT 10;

-- REVENUE BY PRODUCT CATEGORY, SORTED DESCENDING
SELECT
    p.category,
    SUM(o.quantity * p.price) AS total_revenue
FROM orders AS o
JOIN products AS p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

-- COUNT OF ORDERS BY PAYMENT METHOD
SELECT payment_method, COUNT(order_id) AS order_count
FROM orders
GROUP BY payment_method;

-- CUSTOMERS WHO SIGNED UP IN 2023 BUT NEVER PLACED AN ORDER
-- Option 1: LEFT JOIN + IS NULL
SELECT
    c.customer_id,
    c.signup_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE c.signup_date >= '2023-01-01'
  AND c.signup_date < '2024-01-01'
  AND o.order_id IS NULL;

-- Option 2: NOT EXISTS (equivalent result, different execution strategy)
SELECT
    c.customer_id,
    c.signup_date
FROM customers c
WHERE c.signup_date >= '2023-01-01'
  AND c.signup_date < '2024-01-01'
  AND NOT EXISTS (
      SELECT 1
      FROM orders o
      WHERE o.customer_id = c.customer_id
  );

-- MONTHLY REVENUE TREND
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    SUM(o.quantity * p.price) AS revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month ASC;

-- MONTH-OVER-MONTH REVENUE GROWTH %
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS month,
        SUM(o.quantity * p.price) AS revenue
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
),
revenue_with_growth AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS revenue_last_month
    FROM monthly_revenue
)
SELECT
    month,
    revenue,
    revenue_last_month,
    CONCAT(
        COALESCE(
            ROUND((revenue - revenue_last_month) / NULLIF(revenue_last_month, 0) * 100, 2), 0
        ), '%'
    ) AS revenue_growth_percentage
FROM revenue_with_growth;

-- AVERAGE ORDER VALUE (AOV)
WITH monthly_total_orders AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS order_month,
        order_id,
        order_date,
        SUM(o.quantity * p.price) AS total_order_amount
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    GROUP BY DATE_FORMAT(order_date, '%Y-%m'), order_id, order_date
)
SELECT
    order_month,
    AVG(total_order_amount) AS average_order_value
FROM monthly_total_orders
GROUP BY order_month
ORDER BY order_month DESC;
