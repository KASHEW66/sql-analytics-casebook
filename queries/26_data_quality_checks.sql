-- Question: Are there any data problems that would make the numbers above wrong?
-- Each row is one check. Anything with issues > 0 is worth a look before trusting a report.

SELECT 'orders with no line items' AS check_name,
       COUNT(*) AS issues,
       GROUP_CONCAT(order_id, ' ') AS example_ids
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = o.order_id)

UNION ALL
SELECT 'payment amount differs from order total',
       COUNT(*),
       GROUP_CONCAT(order_id, ' ')
FROM (
    SELECT p.order_id
    FROM payments p
    JOIN order_totals t ON t.order_id = p.order_id
    GROUP BY p.order_id
    HAVING ABS(SUM(p.amount) - MAX(t.net)) > 1
)

UNION ALL
SELECT 'delivered before shipped', COUNT(*), GROUP_CONCAT(order_id, ' ')
FROM shipments
WHERE delivered_at < shipped_at

UNION ALL
SELECT 'delivered orders with no shipment record', COUNT(*), GROUP_CONCAT(order_id, ' ')
FROM (SELECT o.order_id FROM orders o LEFT JOIN shipments s ON s.order_id = o.order_id
      WHERE o.status = 'delivered' AND s.order_id IS NULL AND EXISTS
            (SELECT 1 FROM order_items oi WHERE oi.order_id = o.order_id))

UNION ALL
SELECT 'orders placed before customer signed up', COUNT(*), GROUP_CONCAT(o.order_id, ' ')
FROM orders o JOIN customers c ON c.customer_id = o.customer_id
WHERE date(o.ordered_at) < c.signup_date

UNION ALL
SELECT 'items sold below cost after discount', COUNT(*), NULL
FROM order_items oi JOIN products p ON p.product_id = oi.product_id
WHERE oi.unit_price * (1 - oi.discount) < p.unit_cost;
