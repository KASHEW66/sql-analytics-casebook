-- Question: How concentrated is revenue? What % of customers account for 50% and 80% of it?

WITH spend AS (
    SELECT customer_id, SUM(net) AS revenue
    FROM order_totals
    WHERE counted
    GROUP BY customer_id
),
cumulative AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY revenue DESC)                               AS rank_no,
        COUNT(*) OVER ()                                                        AS customers,
        SUM(revenue) OVER (ORDER BY revenue DESC ROWS UNBOUNDED PRECEDING)
            / SUM(revenue) OVER ()                                              AS cum_share
    FROM spend
)
SELECT
    MAX(customers)                                                              AS paying_customers,
    ROUND(100.0 * MIN(CASE WHEN cum_share >= 0.5 THEN rank_no END) / MAX(customers), 1) AS pct_customers_for_50pct,
    ROUND(100.0 * MIN(CASE WHEN cum_share >= 0.8 THEN rank_no END) / MAX(customers), 1) AS pct_customers_for_80pct,
    ROUND(100.0 * MAX(CASE WHEN rank_no <= customers / 10 THEN cum_share END), 1)       AS top_10pct_share
FROM cumulative;
