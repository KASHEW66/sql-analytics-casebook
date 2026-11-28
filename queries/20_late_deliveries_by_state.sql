-- Question: In which states are deliveries most often late (more than 5 days after shipping)?

SELECT
    c.state,
    COUNT(*)                                                        AS deliveries,
    SUM(julianday(s.delivered_at) - julianday(s.shipped_at) > 5)    AS late,
    ROUND(100.0 * SUM(julianday(s.delivered_at) - julianday(s.shipped_at) > 5) / COUNT(*), 1) AS late_pct
FROM shipments s
JOIN orders o    ON o.order_id = s.order_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE s.delivered_at IS NOT NULL
GROUP BY c.state
HAVING COUNT(*) >= 100
ORDER BY late_pct DESC;
