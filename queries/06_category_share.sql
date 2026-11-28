-- Question: What share of total revenue does each category contribute, year by year?

WITH cat_year AS (
    SELECT
        c.name                                 AS category,
        strftime('%Y', o.ordered_at)           AS year,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS revenue
    FROM order_items oi
    JOIN orders o     ON o.order_id = oi.order_id
    JOIN products p   ON p.product_id = oi.product_id
    JOIN categories c ON c.category_id = p.category_id
    WHERE o.status IN ('shipped', 'delivered')
    GROUP BY category, year
)
SELECT
    year,
    category,
    ROUND(revenue, 2)                                                      AS revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (PARTITION BY year), 1)      AS pct_of_year
FROM cat_year
ORDER BY year, revenue DESC;
