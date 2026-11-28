-- Question: Which customers with 3+ orders haven't bought in over 90 days? (win-back list)

WITH ref AS (
    SELECT MAX(order_date) AS as_of FROM order_totals
),
summary AS (
    SELECT
        customer_id,
        COUNT(*)            AS orders,
        ROUND(SUM(net), 2)  AS lifetime_revenue,
        MAX(order_date)     AS last_order
    FROM order_totals
    WHERE counted
    GROUP BY customer_id
    HAVING COUNT(*) >= 3
)
SELECT
    c.customer_id,
    c.full_name,
    c.email,
    s.orders,
    s.lifetime_revenue,
    s.last_order,
    CAST(julianday(r.as_of) - julianday(s.last_order) AS INTEGER) AS days_since
FROM summary s
JOIN customers c ON c.customer_id = s.customer_id
CROSS JOIN ref r
WHERE julianday(r.as_of) - julianday(s.last_order) > 90
ORDER BY s.lifetime_revenue DESC;
