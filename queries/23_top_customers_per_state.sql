-- Question: Who are the top 3 customers by revenue in each state? (ties share a rank)

WITH spend AS (
    SELECT c.state, c.customer_id, c.full_name, ROUND(SUM(t.net), 2) AS revenue
    FROM order_totals t
    JOIN customers c ON c.customer_id = t.customer_id
    WHERE t.counted
    GROUP BY c.customer_id
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY state ORDER BY revenue DESC) AS state_rank
    FROM spend
)
SELECT state, state_rank, full_name, revenue
FROM ranked
WHERE state_rank <= 3
ORDER BY state, state_rank;
