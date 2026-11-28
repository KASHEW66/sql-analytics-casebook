-- Question: When do people shop? Orders by day of week and time of day.

SELECT
    CASE strftime('%w', ordered_at)
        WHEN '0' THEN '7 Sun' WHEN '1' THEN '1 Mon' WHEN '2' THEN '2 Tue' WHEN '3' THEN '3 Wed'
        WHEN '4' THEN '4 Thu' WHEN '5' THEN '5 Fri' ELSE '6 Sat'
    END                                                                  AS weekday,
    COUNT(*)                                                             AS orders,
    SUM(CAST(strftime('%H', ordered_at) AS INTEGER) < 12)                AS morning,
    SUM(CAST(strftime('%H', ordered_at) AS INTEGER) BETWEEN 12 AND 16)   AS afternoon,
    SUM(CAST(strftime('%H', ordered_at) AS INTEGER) BETWEEN 17 AND 20)   AS evening,
    SUM(CAST(strftime('%H', ordered_at) AS INTEGER) >= 21)               AS night,
    ROUND(AVG(net), 2)                                                   AS avg_order_value
FROM order_totals
WHERE counted
GROUP BY weekday
ORDER BY weekday;
