-- Question: How fast does each carrier deliver? Median and 90th percentile, not just the average.
-- SQLite has no PERCENTILE_CONT, so percentiles come from ROW_NUMBER over the sorted values.

WITH times AS (
    SELECT
        carrier,
        julianday(delivered_at) - julianday(shipped_at) AS days
    FROM shipments
    WHERE delivered_at IS NOT NULL
      AND delivered_at > shipped_at
),
ranked AS (
    SELECT carrier, days,
           ROW_NUMBER() OVER (PARTITION BY carrier ORDER BY days) AS rn,
           COUNT(*)     OVER (PARTITION BY carrier)               AS n
    FROM times
)
SELECT
    carrier,
    MAX(n)                                                               AS deliveries,
    ROUND(AVG(days), 2)                                                  AS avg_days,
    ROUND(MAX(CASE WHEN rn = CAST(0.5 * n + 0.5 AS INTEGER) THEN days END), 2) AS median_days,
    ROUND(MAX(CASE WHEN rn = CAST(0.9 * n + 0.5 AS INTEGER) THEN days END), 2) AS p90_days,
    ROUND(100.0 * SUM(days > 5) / MAX(n), 1)                             AS pct_over_5_days
FROM ranked
GROUP BY carrier
ORDER BY median_days;
