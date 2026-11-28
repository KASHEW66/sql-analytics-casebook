-- Question: Who are our 20 most valuable customers, and how long have they been buying?

SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(*)                                   AS orders,
    ROUND(SUM(t.net), 2)                       AS lifetime_revenue,
    ROUND(SUM(t.net - t.cost), 2)              AS lifetime_margin,
    MIN(t.order_date)                          AS first_order,
    MAX(t.order_date)                          AS last_order,
    CAST(julianday(MAX(t.order_date)) - julianday(MIN(t.order_date)) AS INTEGER) AS days_active
FROM order_totals t
JOIN customers c ON c.customer_id = t.customer_id
WHERE t.counted
GROUP BY c.customer_id
ORDER BY lifetime_revenue DESC
LIMIT 20;
