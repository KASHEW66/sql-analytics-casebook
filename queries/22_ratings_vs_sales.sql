-- Question: Do better-rated products sell more? Products with at least 30 reviews, worst rated first.

WITH ratings AS (
    SELECT product_id,
           COUNT(*)                         AS reviews,
           ROUND(AVG(rating), 2)            AS avg_rating,
           ROUND(100.0 * SUM(rating <= 2) / COUNT(*), 1) AS pct_negative
    FROM reviews
    GROUP BY product_id
    HAVING COUNT(*) >= 30
),
sales AS (
    SELECT oi.product_id, SUM(oi.quantity) AS units
    FROM order_items oi JOIN orders o ON o.order_id = oi.order_id
    WHERE o.status IN ('shipped', 'delivered')
    GROUP BY oi.product_id
)
SELECT p.name, p.list_price, r.reviews, r.avg_rating, r.pct_negative, s.units
FROM ratings r
JOIN products p ON p.product_id = r.product_id
JOIN sales s    ON s.product_id = r.product_id
ORDER BY r.avg_rating, r.pct_negative DESC;
