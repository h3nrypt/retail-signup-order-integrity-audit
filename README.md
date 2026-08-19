# Retail Sales Dataset — Data Quality Audit & Partial Analysis

**Status: Paused pending a cleaner dataset.** This repo documents a real data quality failure discovered during exploratory analysis, and the queries completed before the decision was made to pause.

## Why This Repo Exists

This was intended to be a full SQL business-questions portfolio project (customer, order, and product analysis). During early exploration, a structural integrity issue was found in `Customers.csv` that undermines any customer-lifecycle analysis (retention, cohort behavior, time-to-first-purchase, etc.) built on top of it. Rather than proceed and produce analysis on broken data, the project is paused here — documented, not hidden — while a more reliable dataset is sourced.

**This is not a failed project. Catching bad data before it corrupts downstream analysis is the job.** An analyst who ships a clean-looking dashboard built on broken foundations is a bigger liability than one who stops and flags it. This repo is evidence of the second behavior, not the first.

To be precise about scope: **referential integrity is clean.** Row counts match source (1,200 customers / 80 products / 4,000 orders), there are zero orphaned foreign keys, and zero duplicate `order_id` values — see [`sql/02_data_verification.sql`](sql/02_data_verification.sql). The failure is isolated to one field: `signup_date`. That's a narrower, more credible finding than "the dataset is unusable" — say exactly what's broken, not more than that.

## Dataset

| File | Rows | Description |
|---|---|---|
| `Customers.csv` | 1,200 | Customer demographics, city, signup date, loyalty status |
| `Orders.csv` | 4,000 | Order-level transactions: customer, product, date, quantity, payment method |
| `products.csv` | 80 | Product catalog: name, category, price |

## The Finding: Signup Date Integrity Failure

**363 of 1,149 customers (31.59%) who placed at least one order have a first order date that predates their signup date** — in some cases by over 300 days.

This is not a handful of edge-case outliers. Nearly a third of active customers show a logical impossibility: they bought something before they had an account. That invalidates any metric that depends on `signup_date` as a true starting point — time-to-first-purchase, cohort retention curves, customer lifetime windows, acquisition-channel timing analysis, etc.

Full methodology, sample rows, and the SQL used to detect this are in [`docs/01-data-quality-audit.md`](docs/01-data-quality-audit.md).

## Work Completed Before Pausing

Eight business questions were built and validated against this dataset before the audit finding halted further work. All are independent of `signup_date` and remain valid, reusable logic against any correctly-structured version of this schema. Full SQL in [`sql/04_business_questions.sql`](sql/04_business_questions.sql):

| # | Question | Technique |
|---|---|---|
| 1 | Total revenue per order | Join + row-level calculation |
| 2 | Top 10 customers by total spend | `GROUP BY` + `ORDER BY` + `LIMIT` |
| 3 | Revenue by product category | `GROUP BY` |
| 4 | Order count by payment method | `COUNT()` + `GROUP BY` |
| 5 | 2023 signups who never ordered | `LEFT JOIN`/`IS NULL` and `NOT EXISTS` (both) |
| 6 | Monthly revenue trend | `DATE_FORMAT` + `GROUP BY` |
| 7 | Month-over-month revenue growth % | CTE + `LAG()` window function |
| 8 | Average Order Value (AOV) by month | CTE + `AVG()` |

See [`docs/02-completed-queries.md`](docs/02-completed-queries.md) for logic notes on each.

## Next Steps

- [ ] Source a dataset with verified referential/temporal integrity, or obtain a corrected version of this one
- [ ] Re-run the signup-date audit as the **first** validation step on any new dataset, before any other analysis
- [ ] Resume the original question set once the customer table passes integrity checks
- [ ] Consider adding this audit query as a standing pre-analysis checklist item for future portfolio projects

## Reproducing the Audit

```sql
-- See docs/01-data-quality-audit.md for full explanation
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
```
