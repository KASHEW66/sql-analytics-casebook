-- Question: How is the payment method mix shifting quarter by quarter? (pivot with conditional aggregation)

SELECT
    strftime('%Y', p.paid_at) || '-Q' || ((CAST(strftime('%m', p.paid_at) AS INTEGER) + 2) / 3) AS quarter,
    COUNT(*) AS payments,
    ROUND(100.0 * SUM(p.method = 'upi')        / COUNT(*), 1) AS upi_pct,
    ROUND(100.0 * SUM(p.method = 'card')       / COUNT(*), 1) AS card_pct,
    ROUND(100.0 * SUM(p.method = 'cod')        / COUNT(*), 1) AS cod_pct,
    ROUND(100.0 * SUM(p.method = 'wallet')     / COUNT(*), 1) AS wallet_pct,
    ROUND(100.0 * SUM(p.method = 'netbanking') / COUNT(*), 1) AS netbanking_pct
FROM payments p
GROUP BY quarter
ORDER BY quarter;
