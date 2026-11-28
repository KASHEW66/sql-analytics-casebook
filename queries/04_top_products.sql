-- Question: Which 10 products bring in the most revenue, and how do they rank on units sold?

WITH product_sales AS (
    SELECT
        p.product_id,
        p.name,
        SUM(oi.quantity)                                       AS units,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS revenue
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status IN ('shipped', 'delivered')
    GROUP BY p.product_id
)
SELECT
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
    RANK() OVER (ORDER BY units DESC)   AS units_rank,
    name,
    units,
    revenue
FROM product_sales
ORDER BY revenue_rank
LIMIT 10;
