# Completed Queries

All queries below were built and validated before the data quality audit halted further work. All live in [`sql/04_business_questions.sql`](../sql/04_business_questions.sql), in the order shown below. None depend on `signup_date`, so all remain structurally valid and reusable once a corrected dataset is in place.

## 1. Total Revenue Per Order
Row-level join of `orders` to `products`, computing `quantity * price` per order. The building block every downstream aggregation reuses.

## 2. Top 10 Customers by Total Spend
`SUM(quantity * price)` grouped by `customer_id`, ordered descending, capped at 10.

## 3. Revenue by Product Category
Same revenue calculation, grouped by `category` instead of customer.

## 4. Order Count by Payment Method
Simple `COUNT()` grouped by `payment_method` — no join required.

## 5. Customers Who Signed Up in 2023 but Never Ordered
Solved two ways to demonstrate both are equivalent:
- **LEFT JOIN + IS NULL** — join customers to orders, keep only rows where no matching order exists.
- **NOT EXISTS** — correlated subquery checking for the absence of any order per customer.

Both return the same 26 customers. Kept both in the file deliberately — knowing two ways to express "absence" and explaining the tradeoff (join-then-filter vs. correlated subquery) is exactly the kind of thing a live technical screen asks for.

## 6. Monthly Revenue Trend
Revenue aggregated by `DATE_FORMAT(order_date, '%Y-%m')`. Foundation for the MoM growth query below.

## 7. Month-over-Month Revenue Growth

**Question answered:** What is total revenue per month, and how does it grow or shrink relative to the prior month?

**Approach:**
- Stage 1 (CTE `monthly_revenue`): aggregate `quantity * price` per month via `orders` joined to `products`.
- Stage 2 (CTE `revenue_with_growth`): use `LAG(revenue) OVER (ORDER BY month)` to pull the previous month's revenue alongside the current row.
- Final SELECT: compute `% growth = (current - previous) / previous * 100`, guarded with `NULLIF()` to prevent division-by-zero and `COALESCE()` to convert the first month's unavoidable `NULL` (no prior month exists) to `0`. Formatted with `CONCAT(..., '%')` as the final step, after all arithmetic is resolved.

**Design notes:**
- Two chained CTEs instead of nested subqueries — same execution result, materially easier to read and explain live.
- `NULLIF` is applied only to the division step, not the subtraction step — zero is a valid input to subtraction, only division breaks on it. Guard the operation that fails, not every occurrence of the variable.

## 8. Average Order Value (AOV) by Month

**Question answered:** What is the average value of a single order, per month?

**Approach:**
- Stage 1 (CTE `monthly_total_orders`): aggregate revenue **per individual order**, grouped by `order_month`, `order_id`, and `order_date`. `order_id` alone is sufficient to guarantee one row per order since it's the primary key — `order_date` is included in the GROUP BY redundantly (functionally dependent on `order_id`) but doesn't change the result.
- Stage 2 (final SELECT): `AVG(total_order_amount)` per month.

**Design notes:**
- `AVG(total_order_amount)` is mathematically identical to `SUM(total_order_amount) / COUNT(order_id)` — the standard AOV formula. `AVG()` isn't a shortcut approximation; it's the same division, just handled by the aggregate function instead of written out manually.
- A window function (`OVER (PARTITION BY ...)`) was deliberately **not** used here — window functions preserve row count, and this question requires collapsing to one row per month. `GROUP BY` is the correct tool for a reduction; a window function would have been the wrong tool despite being the "newer" technique.
