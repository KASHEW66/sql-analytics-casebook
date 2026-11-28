-- Question: What is the cumulative revenue for each year, and the 7-day moving average of daily sales?

WITH daily AS (
    SELECT order_date, SUM(net) AS revenue
    FROM order_totals
    WHERE counted
    GROUP BY order_date
)
SELECT
    order_date,
    ROUND(revenue, 2) AS revenue,
    ROUND(SUM(revenue) OVER (
        PARTITION BY strftime('%Y', order_date)
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS year_to_date,
    ROUND(AVG(revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_7d
FROM daily
ORDER BY order_date;
