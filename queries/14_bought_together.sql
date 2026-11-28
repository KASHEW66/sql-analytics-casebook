-- Question: Which product pairs are most often bought in the same order?
-- Lift > 1 means the pair shows up together more often than chance would suggest.

WITH counted_orders AS (
    SELECT order_id FROM orders WHERE status IN ('shipped', 'delivered')
),
n AS (
    SELECT COUNT(*) AS total FROM counted_orders
),
product_orders AS (
    SELECT oi.product_id, COUNT(*) AS orders
    FROM order_items oi JOIN counted_orders co ON co.order_id = oi.order_id
    GROUP BY oi.product_id
),
pairs AS (
    SELECT a.product_id AS p1, b.product_id AS p2, COUNT(*) AS together
    FROM order_items a
    JOIN order_items b      ON b.order_id = a.order_id AND a.product_id < b.product_id
    JOIN counted_orders co  ON co.order_id = a.order_id
    GROUP BY a.product_id, b.product_id
    HAVING COUNT(*) >= 20
)
SELECT
    pa.name AS product_a,
    pb.name AS product_b,
    pairs.together,
    ROUND(100.0 * pairs.together / po1.orders, 1)                     AS pct_of_a_orders,
    ROUND(1.0 * pairs.together * n.total / (po1.orders * po2.orders), 2) AS lift
FROM pairs
JOIN products pa        ON pa.product_id = pairs.p1
JOIN products pb        ON pb.product_id = pairs.p2
JOIN product_orders po1 ON po1.product_id = pairs.p1
JOIN product_orders po2 ON po2.product_id = pairs.p2
CROSS JOIN n
ORDER BY lift DESC, together DESC
LIMIT 15;
