-- Question: Split customers into RFM quartiles. How many fall into each segment and what do they spend?
-- Recency is measured from the day after the last order in the data, not from today,
-- so the query gives the same answer whenever it's run.

WITH ref AS (
    SELECT date(MAX(order_date), '+1 day') AS as_of FROM order_totals
),
base AS (
    SELECT
        customer_id,
        CAST(julianday((SELECT as_of FROM ref)) - julianday(MAX(order_date)) AS INTEGER) AS recency_days,
        COUNT(*)  AS frequency,
        SUM(net)  AS monetary
    FROM order_totals
    WHERE counted
    GROUP BY customer_id
),
scored AS (
    SELECT *,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r,
        NTILE(4) OVER (ORDER BY frequency)         AS f,
        NTILE(4) OVER (ORDER BY monetary)          AS m
    FROM base
),
labelled AS (
    SELECT *,
        CASE
            WHEN r = 4 AND f >= 3 THEN 'Champions'
            WHEN r >= 3 AND f >= 3 THEN 'Loyal'
            WHEN r <= 2 AND m = 4 THEN 'High value, lapsing'
            WHEN r = 4 AND f <= 2 THEN 'Recent first-timers'
            WHEN r = 1 AND f = 1 THEN 'Lost'
            ELSE 'Middle'
        END AS segment
    FROM scored
)
SELECT
    segment,
    COUNT(*)                                             AS customers,
    ROUND(AVG(recency_days))                             AS avg_recency_days,
    ROUND(AVG(frequency), 1)                             AS avg_orders,
    ROUND(SUM(monetary), 2)                              AS revenue,
    ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS pct_revenue
FROM labelled
GROUP BY segment
ORDER BY revenue DESC;
