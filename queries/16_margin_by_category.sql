-- Question: Which categories make the most gross margin, in rupees and as a percentage of revenue?

SELECT
    c.name                                                             AS category,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2)     AS revenue,
    ROUND(SUM(oi.quantity * p.unit_cost), 2)                           AS cost,
    ROUND(SUM(oi.quantity * (oi.unit_price * (1 - oi.discount) - p.unit_cost)), 2) AS gross_margin,
    ROUND(100.0 * SUM(oi.quantity * (oi.unit_price * (1 - oi.discount) - p.unit_cost))
          / SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 1)   AS margin_pct
FROM order_items oi
JOIN orders o     ON o.order_id = oi.order_id
JOIN products p   ON p.product_id = oi.product_id
JOIN categories c ON c.category_id = p.category_id
WHERE o.status IN ('shipped', 'delivered')
GROUP BY c.category_id
ORDER BY gross_margin DESC;
