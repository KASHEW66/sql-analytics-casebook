-- Question: How did revenue change month over month, and against the same month last year?
-- LAG(…, 12) only lines up with "last year" because every month has orders; with gaps
-- you'd join on the month string instead.

WITH monthly AS (
    SELECT order_month, ROUND(SUM(net), 2) AS revenue
    FROM order_totals
    WHERE counted
    GROUP BY order_month
)
SELECT
    order_month,
    revenue,
    LAG(revenue) OVER w                                                   AS prev_month,
    ROUND(100.0 * (revenue - LAG(revenue) OVER w) / LAG(revenue) OVER w, 1)         AS mom_pct,
    LAG(revenue, 12) OVER w                                               AS same_month_last_year,
    ROUND(100.0 * (revenue - LAG(revenue, 12) OVER w) / LAG(revenue, 12) OVER w, 1) AS yoy_pct
FROM monthly
WINDOW w AS (ORDER BY order_month)
ORDER BY order_month;
