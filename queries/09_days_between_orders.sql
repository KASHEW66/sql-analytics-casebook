-- Question: How long do repeat customers usually wait between orders?
-- Useful for timing reminder emails.

WITH gaps AS (
    SELECT
        customer_id,
        julianday(order_date) - julianday(LAG(order_date) OVER (
            PARTITION BY customer_id ORDER BY ordered_at
        )) AS gap_days
    FROM order_totals
    WHERE counted
),
valid AS (
    SELECT gap_days FROM gaps WHERE gap_days IS NOT NULL
),
ordered AS (
    SELECT gap_days,
           ROW_NUMBER() OVER (ORDER BY gap_days) AS rn,
           COUNT(*) OVER ()                      AS n
    FROM valid
)
SELECT
    COUNT(*)                                                         AS repeat_orders,
    ROUND(AVG(gap_days), 1)                                          AS avg_gap_days,
    MAX(CASE WHEN rn = CAST(0.50 * n + 0.5 AS INTEGER) THEN gap_days END) AS median_gap_days,
    MAX(CASE WHEN rn = CAST(0.25 * n + 0.5 AS INTEGER) THEN gap_days END) AS p25_gap_days,
    MAX(CASE WHEN rn = CAST(0.75 * n + 0.5 AS INTEGER) THEN gap_days END) AS p75_gap_days,
    ROUND(100.0 * SUM(gap_days <= 30) / COUNT(*), 1)                 AS pct_within_30_days
FROM ordered;
