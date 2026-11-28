-- Question: What share of customers who ever bought came back for a second order?
-- Also shows how customers are distributed by number of orders.

WITH per_customer AS (
    SELECT customer_id, COUNT(*) AS orders
    FROM order_totals
    WHERE counted
    GROUP BY customer_id
),
buckets AS (
    SELECT
        CASE
            WHEN orders = 1 THEN '1'
            WHEN orders = 2 THEN '2'
            WHEN orders BETWEEN 3 AND 5 THEN '3-5'
            WHEN orders BETWEEN 6 AND 10 THEN '6-10'
            ELSE '11+'
        END AS order_bucket,
        MIN(orders) AS sort_key,
        COUNT(*) AS customers
    FROM per_customer
    GROUP BY order_bucket
)
SELECT
    order_bucket,
    customers,
    ROUND(100.0 * customers / SUM(customers) OVER (), 1) AS pct_customers,
    ROUND(100.0 * (SELECT COUNT(*) FROM per_customer WHERE orders >= 2)
                / (SELECT COUNT(*) FROM per_customer), 1) AS repeat_rate_pct
FROM buckets
ORDER BY sort_key;
