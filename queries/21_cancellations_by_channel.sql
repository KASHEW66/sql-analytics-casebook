-- Question: What are the cancellation and return rates by sales channel, and how much revenue do they cost us?

SELECT
    channel,
    COUNT(*)                                                    AS orders,
    ROUND(100.0 * SUM(status = 'cancelled') / COUNT(*), 1)      AS cancel_pct,
    ROUND(100.0 * SUM(status = 'returned')  / COUNT(*), 1)      AS return_pct,
    ROUND(SUM(CASE WHEN status IN ('cancelled', 'returned') THEN net ELSE 0 END), 2) AS lost_revenue
FROM order_totals
GROUP BY channel
ORDER BY cancel_pct DESC;
