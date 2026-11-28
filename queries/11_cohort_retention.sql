-- Question: Of the customers who first bought in a given month, what % bought again 1, 2, 3 and 6 months later?

WITH activity AS (
    SELECT DISTINCT customer_id, order_month
    FROM order_totals
    WHERE counted
),
cohorts AS (
    SELECT customer_id, MIN(order_month) AS cohort
    FROM activity
    GROUP BY customer_id
),
aged AS (
    SELECT
        c.cohort,
        a.customer_id,
        (CAST(substr(a.order_month, 1, 4) AS INTEGER) - CAST(substr(c.cohort, 1, 4) AS INTEGER)) * 12
          + CAST(substr(a.order_month, 6, 2) AS INTEGER) - CAST(substr(c.cohort, 6, 2) AS INTEGER) AS month_n
    FROM activity a
    JOIN cohorts c ON c.customer_id = a.customer_id
)
SELECT
    cohort,
    COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_id END) AS cohort_size,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_n = 1 THEN customer_id END)
          / COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_id END), 1) AS m1_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_n = 2 THEN customer_id END)
          / COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_id END), 1) AS m2_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_n = 3 THEN customer_id END)
          / COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_id END), 1) AS m3_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_n = 6 THEN customer_id END)
          / COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_id END), 1) AS m6_pct
FROM aged
GROUP BY cohort
ORDER BY cohort;
