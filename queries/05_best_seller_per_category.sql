-- Question: What is the best-selling product (by revenue) in each category?

WITH ranked AS (
    SELECT
        c.name AS category,
        p.name AS product,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS revenue,
        ROW_NUMBER() OVER (
            PARTITION BY c.category_id
            ORDER BY SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) DESC
        ) AS rn
    FROM order_items oi
    JOIN orders o     ON o.order_id = oi.order_id
    JOIN products p   ON p.product_id = oi.product_id
    JOIN categories c ON c.category_id = p.category_id
    WHERE o.status IN ('shipped', 'delivered')
    GROUP BY c.category_id, p.product_id
)
SELECT category, product, revenue
FROM ranked
WHERE rn = 1
ORDER BY revenue DESC;
