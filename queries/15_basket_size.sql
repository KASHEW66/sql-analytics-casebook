-- Question: How many distinct items are in a typical order, and do bigger baskets come from a particular channel?

WITH baskets AS (
    SELECT o.order_id, o.channel, COUNT(*) AS lines, t.net
    FROM orders o
    JOIN order_items oi  ON oi.order_id = o.order_id
    JOIN order_totals t  ON t.order_id = o.order_id
    WHERE t.counted
    GROUP BY o.order_id
)
SELECT
    channel,
    COUNT(*)                                       AS orders,
    ROUND(AVG(lines), 2)                           AS avg_items,
    ROUND(100.0 * SUM(lines = 1) / COUNT(*), 1)    AS pct_single_item,
    ROUND(100.0 * SUM(lines >= 3) / COUNT(*), 1)   AS pct_three_plus,
    ROUND(AVG(net), 2)                             AS avg_order_value
FROM baskets
GROUP BY channel
UNION ALL
SELECT 'all', COUNT(*), ROUND(AVG(lines), 2), ROUND(100.0 * SUM(lines = 1) / COUNT(*), 1),
       ROUND(100.0 * SUM(lines >= 3) / COUNT(*), 1), ROUND(AVG(net), 2)
FROM baskets;
