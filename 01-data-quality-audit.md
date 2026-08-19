# Data Quality Audit: Signup Date vs. First Order Date

## Hypothesis Tested

A customer's `signup_date` should always be earlier than (or equal to, for same-day signup-and-purchase) their first `order_date`. A customer cannot logically place an order before they have an account.

## Method

For every customer with at least one order, compare `signup_date` against `MIN(order_date)`. Flag any row where `first_order_date < signup_date`.

### SQL

```sql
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

`days_before_signup` is negative for every flagged row — a positive value would mean the order legitimately came after signup, which is the expected/valid case and is excluded by the `HAVING` filter.

## Results

| Metric | Value |
|---|---|
| Customers with at least one order | 1,149 |
| Customers where first order predates signup | **363** |
| Percentage affected | **31.59%** |
| Worst-case gap | 323 days (order placed) before signup |
| Mean gap (flagged rows only) | ~132 days before signup |
| Median gap (flagged rows only) | ~129 days before signup |

## Sample of Flagged Rows

| customer_id | signup_date | first_order_date | days_before_signup |
|---|---|---|---|
| C0012 | 2023-11-09 | 2023-01-10 | -303 |
| C0015 | 2023-12-01 | 2023-03-15 | -261 |
| C0001 | 2023-10-17 | 2023-02-24 | -235 |
| C0005 | 2023-10-28 | 2023-03-31 | -211 |
| C0011 | 2023-08-15 | 2023-02-24 | -172 |
| C0026 | 2023-10-19 | 2023-06-08 | -133 |
| C0021 | 2023-08-21 | 2023-04-11 | -132 |
| C0025 | 2023-07-21 | 2023-06-05 | -46 |
| C0010 | 2023-01-23 | 2023-01-07 | -16 |
| C0022 | 2023-06-06 | 2023-06-04 | -2 |

Full list of all 363 flagged customer IDs: [`flagged_customers.csv`](flagged_customers.csv).

## Why This Matters

This is not cosmetic. `signup_date` is a foundational field for several common analyses:

- **Time-to-first-purchase** — meaningless if the "purchase" precedes the "signup" it's measured against.
- **Cohort retention curves** — cohorts are typically built by signup month; if signup dates are unreliable, cohort assignment itself is unreliable.
- **Acquisition/marketing attribution timing** — any story about "customer signed up, then converted within X days" collapses if a third of the sample violates causality.
- **Loyalty program eligibility windows** — if tied to signup date, eligibility calculations inherit the same corruption.

A 31.59% failure rate rules out treating this as noise or a handful of manual-entry typos. At that rate, the field cannot be trusted as-is for any signup-date-dependent metric.

## What Was NOT Assumed

- No attempt was made to "fix" the dates (e.g., swapping signup and first-order values) — there's no way to know which field is actually wrong (signup_date could be corrupted, or the order could be mis-attributed to the wrong customer_id, or order_date itself could be wrong). Guessing at a fix would introduce fabricated data into the analysis.
- No rows were silently dropped and re-analyzed without disclosure — that would misrepresent the completeness of the dataset to anyone reviewing this portfolio.

## Conclusion

The dataset is not fit for any analysis depending on `signup_date` integrity in its current form. Work depending on this field is paused until a corrected dataset is available.
