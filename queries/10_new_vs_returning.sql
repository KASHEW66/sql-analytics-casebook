-- Question: Each month, how much revenue came from first-time buyers versus returning customers?

WITH first_order AS (
    SELECT customer_id, MIN(ordered_at) AS first_at
    FROM order_totals
    WHERE counted
    GROUP BY customer_id
)
SELECT
    t.order_month,
    COUNT(DISTINCT CASE WHEN t.ordered_at = f.first_at THEN t.customer_id END)  AS new_customers,
    COUNT(DISTINCT CASE WHEN t.ordered_at > f.first_at THEN t.customer_id END)  AS returning_customers,
    ROUND(SUM(CASE WHEN t.ordered_at = f.first_at THEN t.net ELSE 0 END), 2)    AS new_revenue,
    ROUND(SUM(CASE WHEN t.ordered_at > f.first_at THEN t.net ELSE 0 END), 2)    AS returning_revenue,
    ROUND(100.0 * SUM(CASE WHEN t.ordered_at > f.first_at THEN t.net ELSE 0 END) / SUM(t.net), 1)
                                                                                AS returning_share_pct
FROM order_totals t
JOIN first_order f ON f.customer_id = t.customer_id
WHERE t.counted
GROUP BY t.order_month
ORDER BY t.order_month;
