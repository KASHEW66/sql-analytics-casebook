-- Question: How much did we sell each month, and what was the average order value?
-- Only shipped/delivered orders count as revenue.

SELECT
    order_month,
    COUNT(*)                        AS orders,
    SUM(units)                      AS units,
    ROUND(SUM(net), 2)              AS revenue,
    ROUND(SUM(net) / COUNT(*), 2)   AS avg_order_value
FROM order_totals
WHERE counted
GROUP BY order_month
ORDER BY order_month;
