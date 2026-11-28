-- Question: How do discounts affect units sold and margin per line?

SELECT
    CASE
        WHEN oi.discount = 0     THEN '0%'
        WHEN oi.discount <= 0.05 THEN '1-5%'
        WHEN oi.discount <= 0.10 THEN '6-10%'
        WHEN oi.discount <= 0.20 THEN '11-20%'
        ELSE '21%+'
    END                                                         AS discount_band,
    COUNT(*)                                                    AS order_lines,
    ROUND(AVG(oi.quantity), 2)                                  AS avg_units_per_line,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS revenue,
    ROUND(100.0 * SUM(oi.quantity * (oi.unit_price * (1 - oi.discount) - p.unit_cost))
          / SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 1) AS margin_pct
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status IN ('shipped', 'delivered')
GROUP BY discount_band
ORDER BY MIN(oi.discount);
