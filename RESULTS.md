# Results

Output of every query against the sample database (`python -m casebook.runner report`).
Long results are cut to the first 15 rows.

## 01. How much did we sell each month, and what was the average order value?

[`queries/01_monthly_revenue.sql`](queries/01_monthly_revenue.sql)

| order_month | orders | units | revenue | avg_order_value |
|---|---|---|---|---|
| 2024-01 | 204 | 514 | 590,042.20 | 2,892.36 |
| 2024-02 | 190 | 509 | 588,217.60 | 3,095.88 |
| 2024-03 | 207 | 477 | 564,194.50 | 2,725.58 |
| 2024-04 | 184 | 472 | 513,513.90 | 2,790.84 |
| 2024-05 | 209 | 508 | 618,946.15 | 2,961.46 |
| 2024-06 | 202 | 509 | 588,352.55 | 2,912.64 |
| 2024-07 | 221 | 572 | 684,929.60 | 3,099.23 |
| 2024-08 | 265 | 628 | 708,077.65 | 2,671.99 |
| 2024-09 | 251 | 589 | 676,895.20 | 2,696.79 |
| 2024-10 | 433 | 1096 | 1,107,400.90 | 2,557.51 |
| 2024-11 | 413 | 1070 | 1,077,421.75 | 2,608.77 |
| 2024-12 | 308 | 761 | 856,569.35 | 2,781.07 |
| 2025-01 | 257 | 652 | 770,635.05 | 2,998.58 |
| 2025-02 | 196 | 500 | 580,469.25 | 2,961.58 |
| 2025-03 | 233 | 575 | 692,351.10 | 2,971.46 |

_9 more rows not shown_

## 02. How did revenue change month over month, and against the same month last year?

[`queries/02_revenue_growth.sql`](queries/02_revenue_growth.sql)

| order_month | revenue | prev_month | mom_pct | same_month_last_year | yoy_pct |
|---|---|---|---|---|---|
| 2024-01 | 590,042.20 |  |  |  |  |
| 2024-02 | 588,217.60 | 590,042.20 | -0.3 |  |  |
| 2024-03 | 564,194.50 | 588,217.60 | -4.1 |  |  |
| 2024-04 | 513,513.90 | 564,194.50 | -9 |  |  |
| 2024-05 | 618,946.15 | 513,513.90 | 20.5 |  |  |
| 2024-06 | 588,352.55 | 618,946.15 | -4.9 |  |  |
| 2024-07 | 684,929.60 | 588,352.55 | 16.4 |  |  |
| 2024-08 | 708,077.65 | 684,929.60 | 3.4 |  |  |
| 2024-09 | 676,895.20 | 708,077.65 | -4.4 |  |  |
| 2024-10 | 1,107,400.90 | 676,895.20 | 63.6 |  |  |
| 2024-11 | 1,077,421.75 | 1,107,400.90 | -2.7 |  |  |
| 2024-12 | 856,569.35 | 1,077,421.75 | -20.5 |  |  |
| 2025-01 | 770,635.05 | 856,569.35 | -10 | 590,042.20 | 30.6 |
| 2025-02 | 580,469.25 | 770,635.05 | -24.7 | 588,217.60 | -1.3 |
| 2025-03 | 692,351.10 | 580,469.25 | 19.3 | 564,194.50 | 22.7 |

_9 more rows not shown_

## 03. What is the cumulative revenue for each year, and the 7-day moving average of daily sales?

[`queries/03_running_total.sql`](queries/03_running_total.sql)

| order_date | revenue | year_to_date | moving_avg_7d |
|---|---|---|---|
| 2024-01-01 | 32,207.15 | 32,207.15 | 32,207.15 |
| 2024-01-02 | 33,573.10 | 65,780.25 | 32,890.13 |
| 2024-01-03 | 18,977.15 | 84,757.40 | 28,252.47 |
| 2024-01-04 | 8,547.05 | 93,304.45 | 23,326.11 |
| 2024-01-05 | 9,308.60 | 102,613.05 | 20,522.61 |
| 2024-01-06 | 36,099.20 | 138,712.25 | 23,118.71 |
| 2024-01-07 | 14,817.05 | 153,529.30 | 21,932.76 |
| 2024-01-08 | 15,705.05 | 169,234.35 | 19,575.31 |
| 2024-01-09 | 19,989.00 | 189,223.35 | 17,634.73 |
| 2024-01-10 | 28,906.65 | 218,130.00 | 19,053.23 |
| 2024-01-11 | 27,197.25 | 245,327.25 | 21,717.54 |
| 2024-01-12 | 19,731.10 | 265,058.35 | 23,206.47 |
| 2024-01-13 | 11,340.30 | 276,398.65 | 19,669.49 |
| 2024-01-14 | 23,709.10 | 300,107.75 | 20,939.78 |
| 2024-01-15 | 16,246.20 | 316,353.95 | 21,017.09 |

_716 more rows not shown_

## 04. Which 10 products bring in the most revenue, and how do they rank on units sold?

[`queries/04_top_products.sql`](queries/04_top_products.sql)

| revenue_rank | units_rank | name | units | revenue |
|---|---|---|---|---|
| 1 | 8 | Mechanical Keyboard | 710 | 2,758,510.20 |
| 2 | 5 | Laptop Stand | 798 | 1,161,425.20 |
| 3 | 18 | Bluetooth Speaker | 346 | 1,109,453.70 |
| 4 | 26 | Over-ear Headphones | 218 | 1,055,788.80 |
| 5 | 1 | Wireless Mouse | 1155 | 893,561.65 |
| 6 | 21 | Webcam 1080p | 301 | 814,928.85 |
| 7 | 14 | Fast Charger 33W | 585 | 734,129.85 |
| 8 | 28 | Fitness Band | 209 | 607,147.55 |
| 9 | 12 | Smart Plug | 620 | 599,999.40 |
| 10 | 9 | Yoga Mat | 682 | 592,845.55 |

## 05. What is the best-selling product (by revenue) in each category?

[`queries/05_best_seller_per_category.sql`](queries/05_best_seller_per_category.sql)

| category | product | revenue |
|---|---|---|
| Computer Accessories | Mechanical Keyboard | 2,758,510.20 |
| Audio | Bluetooth Speaker | 1,109,453.70 |
| Mobile Accessories | Fast Charger 33W | 734,129.85 |
| Fitness | Fitness Band | 607,147.55 |
| Home | Smart Plug | 599,999.40 |
| Kitchen | Lunch Box Set | 501,731.90 |
| Personal Care | Electric Toothbrush | 475,663.10 |
| Stationery | Desk Organizer | 440,230.20 |

## 06. What share of total revenue does each category contribute, year by year?

[`queries/06_category_share.sql`](queries/06_category_share.sql)

| year | category | revenue | pct_of_year |
|---|---|---|---|
| 2024 | Computer Accessories | 2,680,967.65 | 31.3 |
| 2024 | Audio | 1,510,117.25 | 17.6 |
| 2024 | Mobile Accessories | 1,015,610.30 | 11.8 |
| 2024 | Fitness | 960,635.20 | 11.2 |
| 2024 | Kitchen | 796,643.80 | 9.3 |
| 2024 | Home | 781,616.75 | 9.1 |
| 2024 | Personal Care | 476,589.35 | 5.6 |
| 2024 | Stationery | 352,381.05 | 4.1 |
| 2025 | Computer Accessories | 3,143,914.40 | 32.5 |
| 2025 | Audio | 1,676,752.05 | 17.3 |
| 2025 | Mobile Accessories | 1,122,284.75 | 11.6 |
| 2025 | Fitness | 1,052,570.15 | 10.9 |
| 2025 | Kitchen | 932,753.80 | 9.6 |
| 2025 | Home | 873,008.50 | 9 |
| 2025 | Personal Care | 490,644.00 | 5.1 |

_1 more rows not shown_

## 07. Who are our 20 most valuable customers, and how long have they been buying?

[`queries/07_customer_lifetime_value.sql`](queries/07_customer_lifetime_value.sql)

| customer_id | full_name | city | orders | lifetime_revenue | lifetime_margin | first_order | last_order | days_active |
|---|---|---|---|---|---|---|---|---|
| 744 | Lakshmi Sharma | Jaipur | 177 | 429,627.90 | 243,862.90 | 2024-10-25 | 2025-12-29 | 430 |
| 1240 | Zoya Sharma | Chennai | 116 | 365,880.85 | 205,065.85 | 2024-08-25 | 2025-12-29 | 491 |
| 917 | Rohan Nair | Ahmedabad | 117 | 303,023.50 | 172,923.50 | 2024-05-11 | 2025-12-16 | 584 |
| 251 | Zoya Verma | Jaipur | 85 | 224,613.85 | 128,533.85 | 2024-01-02 | 2025-12-15 | 713 |
| 660 | Vikram Banerjee | Pune | 63 | 189,556.40 | 104,066.40 | 2024-09-18 | 2025-12-11 | 449 |
| 632 | Varun Verma | Delhi | 57 | 160,510.25 | 90,105.25 | 2024-07-23 | 2025-11-18 | 483 |
| 1110 | Ananya Kulkarni | Kolkata | 45 | 129,293.25 | 74,153.25 | 2024-01-25 | 2025-12-27 | 702 |
| 1221 | Lakshmi Banerjee | Hyderabad | 38 | 111,257.05 | 62,982.05 | 2024-03-19 | 2025-11-26 | 617 |
| 120 | Karan Chopra | Mumbai | 40 | 106,289.70 | 62,589.70 | 2024-01-06 | 2025-10-24 | 657 |
| 79 | Arjun Shah | Lucknow | 26 | 97,964.70 | 54,239.70 | 2024-01-06 | 2025-11-15 | 679 |
| 374 | Rahul Kulkarni | Mysuru | 42 | 93,303.60 | 55,748.60 | 2024-03-18 | 2025-12-20 | 642 |
| 721 | Karan Banerjee | Hyderabad | 37 | 92,064.95 | 53,059.95 | 2024-03-03 | 2025-11-06 | 613 |
| 791 | Fatima Iyer | Ahmedabad | 28 | 86,701.95 | 48,206.95 | 2024-10-11 | 2025-12-14 | 429 |
| 933 | Meera Menon | Pune | 28 | 86,380.75 | 48,385.75 | 2024-02-10 | 2025-12-29 | 688 |
| 692 | Rahul Verma | Coimbatore | 28 | 83,827.05 | 47,547.05 | 2024-03-19 | 2025-11-23 | 614 |

_5 more rows not shown_

## 08. What share of customers who ever bought came back for a second order?

[`queries/08_repeat_purchase_rate.sql`](queries/08_repeat_purchase_rate.sql)

| order_bucket | customers | pct_customers | repeat_rate_pct |
|---|---|---|---|
| 1 | 262 | 21.1 | 78.9 |
| 2 | 223 | 17.9 | 78.9 |
| 3-5 | 427 | 34.4 | 78.9 |
| 6-10 | 206 | 16.6 | 78.9 |
| 11+ | 125 | 10.1 | 78.9 |

## 09. How long do repeat customers usually wait between orders?

[`queries/09_days_between_orders.sql`](queries/09_days_between_orders.sql)

| repeat_orders | avg_gap_days | median_gap_days | p25_gap_days | p75_gap_days | pct_within_30_days |
|---|---|---|---|---|---|
| 5295 | 65 | 32 | 9 | 86 | 48.7 |

## 10. Each month, how much revenue came from first-time buyers versus returning customers?

[`queries/10_new_vs_returning.sql`](queries/10_new_vs_returning.sql)

| order_month | new_customers | returning_customers | new_revenue | returning_revenue | returning_share_pct |
|---|---|---|---|---|---|
| 2024-01 | 136 | 43 | 418,242.25 | 171,799.95 | 29.1 |
| 2024-02 | 79 | 70 | 230,485.45 | 357,732.15 | 60.8 |
| 2024-03 | 74 | 98 | 237,649.70 | 326,544.80 | 57.9 |
| 2024-04 | 47 | 97 | 114,181.70 | 399,332.20 | 77.8 |
| 2024-05 | 56 | 114 | 160,579.05 | 458,367.10 | 74.1 |
| 2024-06 | 38 | 116 | 88,790.95 | 499,561.60 | 84.9 |
| 2024-07 | 46 | 122 | 152,525.20 | 532,404.40 | 77.7 |
| 2024-08 | 64 | 144 | 158,024.25 | 550,053.40 | 77.7 |
| 2024-09 | 38 | 149 | 102,172.30 | 574,722.90 | 84.9 |
| 2024-10 | 73 | 237 | 145,219.40 | 962,181.50 | 86.9 |
| 2024-11 | 46 | 230 | 90,969.35 | 986,452.40 | 91.6 |
| 2024-12 | 36 | 192 | 93,949.70 | 762,619.65 | 89 |
| 2025-01 | 35 | 160 | 103,107.80 | 667,527.25 | 86.6 |
| 2025-02 | 31 | 123 | 94,224.05 | 486,245.20 | 83.8 |
| 2025-03 | 46 | 144 | 134,218.10 | 558,133.00 | 80.6 |

_9 more rows not shown_

## 11. Of the customers who first bought in a given month, what % bought again 1, 2, 3 and 6 months later?

[`queries/11_cohort_retention.sql`](queries/11_cohort_retention.sql)

| cohort | cohort_size | m1_pct | m2_pct | m3_pct | m6_pct |
|---|---|---|---|---|---|
| 2024-01 | 136 | 37.5 | 33.8 | 32.4 | 27.9 |
| 2024-02 | 79 | 41.8 | 25.3 | 24.1 | 21.5 |
| 2024-03 | 74 | 33.8 | 39.2 | 35.1 | 27 |
| 2024-04 | 47 | 27.7 | 12.8 | 17 | 38.3 |
| 2024-05 | 56 | 25 | 26.8 | 35.7 | 28.6 |
| 2024-06 | 38 | 21.1 | 23.7 | 42.1 | 21.1 |
| 2024-07 | 46 | 17.4 | 15.2 | 41.3 | 15.2 |
| 2024-08 | 64 | 18.8 | 35.9 | 35.9 | 12.5 |
| 2024-09 | 38 | 39.5 | 42.1 | 23.7 | 21.1 |
| 2024-10 | 73 | 30.1 | 27.4 | 24.7 | 16.4 |
| 2024-11 | 46 | 32.6 | 26.1 | 8.7 | 15.2 |
| 2024-12 | 36 | 22.2 | 13.9 | 11.1 | 8.3 |
| 2025-01 | 35 | 8.6 | 11.4 | 8.6 | 11.4 |
| 2025-02 | 31 | 19.4 | 16.1 | 12.9 | 12.9 |
| 2025-03 | 46 | 30.4 | 19.6 | 13 | 17.4 |

_9 more rows not shown_

## 12. Split customers into RFM quartiles. How many fall into each segment and what do they spend?

[`queries/12_rfm_segments.sql`](queries/12_rfm_segments.sql)

| segment | customers | avg_recency_days | avg_orders | revenue | pct_revenue |
|---|---|---|---|---|---|
| Champions | 179 | 18 | 12.7 | 6,457,708.65 | 35.4 |
| Loyal | 178 | 58 | 9 | 4,490,405.65 | 24.6 |
| Middle | 551 | 172 | 2.8 | 3,829,759.65 | 21 |
| High value, lapsing | 101 | 183 | 7.5 | 2,583,154.40 | 14.2 |
| Recent first-timers | 131 | 20 | 1.8 | 595,416.70 | 3.3 |
| Lost | 103 | 354 | 1.2 | 289,164.35 | 1.6 |

## 13. Which customers with 3+ orders haven't bought in over 90 days? (win-back list)

[`queries/13_lapsed_customers.sql`](queries/13_lapsed_customers.sql)

| customer_id | full_name | email | orders | lifetime_revenue | last_order | days_since |
|---|---|---|---|---|---|---|
| 579 | Ananya Das | ananya.das579@example.com | 23 | 65,219.25 | 2025-09-20 | 102 |
| 143 | Joseph Iyer | joseph.iyer143@example.com | 16 | 54,110.10 | 2025-09-05 | 117 |
| 502 | Rohan Gupta | rohan.gupta502@example.com | 13 | 52,157.85 | 2025-08-06 | 147 |
| 95 | Tanvi Shah | tanvi.shah95@example.com | 16 | 50,378.95 | 2025-06-22 | 192 |
| 980 | Rahul Menon | rahul.menon980@example.com | 18 | 49,509.10 | 2025-09-27 | 95 |
| 404 | Arjun Chopra | arjun.chopra404@example.com | 11 | 48,607.15 | 2025-09-12 | 110 |
| 1333 | Joseph Gupta | joseph.gupta1333@example.com | 14 | 43,257.10 | 2025-09-19 | 103 |
| 263 | Aditya Iyer | aditya.iyer263@example.com | 11 | 38,305.65 | 2025-09-06 | 116 |
| 1227 | Joseph Reddy | joseph.reddy1227@example.com | 10 | 36,878.15 | 2025-08-16 | 137 |
| 671 | Lakshmi Pillai | lakshmi.pillai671@example.com | 9 | 36,272.50 | 2025-03-20 | 286 |
| 76 | Ishaan Fernandes | ishaan.fernandes76@example.com | 9 | 35,621.80 | 2024-12-21 | 375 |
| 1019 | Rohan Fernandes | rohan.fernandes1019@example.com | 6 | 34,786.75 | 2025-07-20 | 164 |
| 925 | Fatima Singh | fatima.singh925@example.com | 10 | 34,229.50 | 2025-09-02 | 120 |
| 3 | Meera Sharma | meera.sharma3@example.com | 6 | 32,642.15 | 2025-01-19 | 346 |
| 69 | Nisha Shah | nisha.shah69@example.com | 8 | 32,402.10 | 2025-04-11 | 264 |

_279 more rows not shown_

## 14. Which product pairs are most often bought in the same order?

[`queries/14_bought_together.sql`](queries/14_bought_together.sql)

| product_a | product_b | together | pct_of_a_orders | lift |
|---|---|---|---|---|
| Yoga Mat | Resistance Bands | 371 | 63.4 | 6.04 |
| Fast Charger 33W | USB-C Cable 1m | 347 | 71.5 | 5.22 |
| Phone Case | Tempered Glass | 354 | 52.1 | 4.2 |
| Wireless Mouse | Mechanical Keyboard | 362 | 37 | 4.04 |
| Wireless Mouse | Laptop Stand | 382 | 39.1 | 3.88 |
| Electric Kettle | Lunch Box Set | 22 | 9.2 | 1.23 |
| Smart Plug | Wall Clock | 24 | 4.5 | 1.2 |
| Mechanical Keyboard | LED Desk Lamp | 22 | 3.7 | 1.2 |
| Fast Charger 33W | Wired Earphones | 42 | 8.7 | 1.11 |
| Phone Case | LED Desk Lamp | 23 | 3.4 | 1.11 |
| Tempered Glass | LED Desk Lamp | 27 | 3.3 | 1.09 |
| Mechanical Keyboard | Skipping Rope | 28 | 4.7 | 1.08 |
| Fast Charger 33W | Desk Organizer | 43 | 8.9 | 1.06 |
| Laptop Stand | Wall Clock | 26 | 4 | 1.06 |
| USB-C Cable 1m | Fitness Band | 25 | 2.8 | 1.06 |

## 15. How many distinct items are in a typical order, and do bigger baskets come from a particular channel?

[`queries/15_basket_size.sql`](queries/15_basket_size.sql)

| channel | orders | avg_items | pct_single_item | pct_three_plus | avg_order_value |
|---|---|---|---|---|---|
| app | 3044 | 2.12 | 41.7 | 37 | 2,813.74 |
| marketplace | 1228 | 2.15 | 41.3 | 37.9 | 2,773.58 |
| web | 2266 | 2.12 | 42 | 36.4 | 2,769.04 |
| all | 6538 | 2.13 | 41.7 | 37 | 2,790.70 |

## 16. Which categories make the most gross margin, in rupees and as a percentage of revenue?

[`queries/16_margin_by_category.sql`](queries/16_margin_by_category.sql)

| category | revenue | cost | gross_margin | margin_pct |
|---|---|---|---|---|
| Computer Accessories | 5,824,882.05 | 2,730,620.00 | 3,094,262.05 | 53.1 |
| Audio | 3,186,869.30 | 1,557,590.00 | 1,629,279.30 | 51.1 |
| Mobile Accessories | 2,137,895.05 | 695,825.00 | 1,442,070.05 | 67.5 |
| Fitness | 2,013,205.35 | 795,590.00 | 1,217,615.35 | 60.5 |
| Kitchen | 1,729,397.60 | 721,770.00 | 1,007,627.60 | 58.3 |
| Home | 1,654,625.25 | 651,040.00 | 1,003,585.25 | 60.7 |
| Personal Care | 967,233.35 | 461,640.00 | 505,593.35 | 52.3 |
| Stationery | 731,501.45 | 240,855.00 | 490,646.45 | 67.1 |

## 17. How do discounts affect units sold and margin per line?

[`queries/17_discount_impact.sql`](queries/17_discount_impact.sql)

| discount_band | order_lines | avg_units_per_line | revenue | margin_pct |
|---|---|---|---|---|
| 0% | 10,321 | 1.17 | 13,965,993.00 | 58.2 |
| 1-5% | 1834 | 1.19 | 2,403,655.80 | 55.9 |
| 6-10% | 642 | 1.22 | 780,720.30 | 54.3 |
| 11-20% | 551 | 1.18 | 589,080.80 | 48.1 |
| 21%+ | 573 | 1.16 | 506,159.50 | 41.1 |

## 18. How is the payment method mix shifting quarter by quarter? (pivot with conditional aggregation)

[`queries/18_payment_mix.sql`](queries/18_payment_mix.sql)

| quarter | payments | upi_pct | card_pct | cod_pct | wallet_pct | netbanking_pct |
|---|---|---|---|---|---|---|
| 2024-Q1 | 648 | 48.1 | 20.7 | 19.3 | 6 | 5.9 |
| 2024-Q2 | 649 | 44.7 | 20.3 | 20.6 | 7.4 | 6.9 |
| 2024-Q3 | 804 | 44.4 | 24.4 | 19.9 | 6 | 5.3 |
| 2024-Q4 | 1245 | 45.3 | 19.7 | 22.4 | 5.5 | 7.1 |
| 2025-Q1 | 741 | 46 | 21.7 | 22.7 | 4.9 | 4.7 |
| 2025-Q2 | 770 | 47.9 | 20.4 | 19.1 | 5.7 | 6.9 |
| 2025-Q3 | 912 | 44.7 | 21.4 | 20 | 7.3 | 6.6 |
| 2025-Q4 | 1341 | 44.3 | 22.2 | 20.7 | 6.6 | 6.2 |

## 19. How fast does each carrier deliver? Median and 90th percentile, not just the average.

[`queries/19_delivery_time_by_carrier.sql`](queries/19_delivery_time_by_carrier.sql)

| carrier | deliveries | avg_days | median_days | p90_days | pct_over_5_days |
|---|---|---|---|---|---|
| BlueDart | 2043 | 2.07 | 2.01 | 3.22 | 0.2 |
| Delhivery | 2353 | 2.96 | 2.89 | 4.79 | 7.7 |
| Ecom Express | 1457 | 4.05 | 4 | 6.56 | 31.6 |
| India Post | 1032 | 6.09 | 5.87 | 9.95 | 63.9 |

## 20. In which states are deliveries most often late (more than 5 days after shipping)?

[`queries/20_late_deliveries_by_state.sql`](queries/20_late_deliveries_by_state.sql)

| state | deliveries | late | late_pct |
|---|---|---|---|
| KL | 319 | 74 | 23.2 |
| AS | 381 | 80 | 21 |
| KA | 854 | 171 | 20 |
| WB | 356 | 70 | 19.7 |
| UP | 431 | 84 | 19.5 |
| RJ | 764 | 147 | 19.2 |
| GJ | 562 | 107 | 19 |
| TN | 888 | 165 | 18.6 |
| MH | 930 | 170 | 18.3 |
| DL | 552 | 98 | 17.8 |
| TG | 489 | 86 | 17.6 |
| CH | 360 | 55 | 15.3 |

## 21. What are the cancellation and return rates by sales channel, and how much revenue do they cost us?

[`queries/21_cancellations_by_channel.sql`](queries/21_cancellations_by_channel.sql)

| channel | orders | cancel_pct | return_pct | lost_revenue |
|---|---|---|---|---|
| marketplace | 1455 | 11 | 4.4 | 570,254.55 |
| app | 3465 | 7 | 5 | 1,194,946.15 |
| web | 2584 | 6.9 | 5.1 | 846,906.70 |

## 22. Do better-rated products sell more? Products with at least 30 reviews, worst rated first.

[`queries/22_ratings_vs_sales.sql`](queries/22_ratings_vs_sales.sql)

| name | list_price | reviews | avg_rating | pct_negative | units |
|---|---|---|---|---|---|
| Over-ear Headphones | 4999 | 33 | 3.73 | 12.1 | 218 |
| Webcam 1080p | 2799 | 44 | 3.84 | 2.3 | 301 |
| Mechanical Keyboard | 3999 | 109 | 3.89 | 11 | 710 |
| Mixer Jar | 1199 | 56 | 3.95 | 8.9 | 303 |
| Bluetooth Speaker | 3299 | 45 | 3.98 | 6.7 | 346 |
| USB-C Cable 1m | 399 | 152 | 3.98 | 6.6 | 1057 |
| Extension Board | 699 | 115 | 3.99 | 5.2 | 762 |
| Sticky Notes | 149 | 73 | 4.01 | 4.1 | 389 |
| Smart Plug | 999 | 106 | 4.02 | 4.7 | 620 |
| Fast Charger 33W | 1299 | 90 | 4.03 | 4.4 | 585 |
| LED Desk Lamp | 1299 | 34 | 4.06 | 5.9 | 226 |
| Wireless Mouse | 799 | 173 | 4.06 | 5.2 | 1155 |
| Lunch Box Set | 899 | 82 | 4.07 | 2.4 | 576 |
| Laptop Stand | 1499 | 122 | 4.11 | 1.6 | 798 |
| Steel Bottle 1L | 599 | 76 | 4.11 | 1.3 | 445 |

_11 more rows not shown_

## 23. Who are the top 3 customers by revenue in each state? (ties share a rank)

[`queries/23_top_customers_per_state.sql`](queries/23_top_customers_per_state.sql)

| state | state_rank | full_name | revenue |
|---|---|---|---|
| AS | 1 | Siddharth Shah | 83,070.30 |
| AS | 2 | Rahul Reddy | 82,206.45 |
| AS | 3 | Zoya Singh | 75,746.95 |
| CH | 1 | Lakshmi Rao | 40,186.00 |
| CH | 2 | Farhan Reddy | 38,216.35 |
| CH | 3 | Meera Sharma | 32,642.15 |
| DL | 1 | Varun Verma | 160,510.25 |
| DL | 2 | Vikram Sharma | 83,226.20 |
| DL | 3 | Nisha Rao | 77,785.70 |
| GJ | 1 | Rohan Nair | 303,023.50 |
| GJ | 2 | Fatima Iyer | 86,701.95 |
| GJ | 3 | Sneha Khan | 55,593.40 |
| KA | 1 | Rahul Kulkarni | 93,303.60 |
| KA | 2 | Arjun Mishra | 66,037.65 |
| KA | 3 | Diya Reddy | 55,345.40 |

_21 more rows not shown_

## 24. When do people shop? Orders by day of week and time of day.

[`queries/24_orders_by_weekday_hour.sql`](queries/24_orders_by_weekday_hour.sql)

| weekday | orders | morning | afternoon | evening | night | avg_order_value |
|---|---|---|---|---|---|---|
| 1 Mon | 938 | 95 | 324 | 368 | 151 | 2,893.34 |
| 2 Tue | 942 | 109 | 308 | 387 | 138 | 2,859.94 |
| 3 Wed | 946 | 100 | 296 | 378 | 172 | 2,617.87 |
| 4 Thu | 903 | 95 | 273 | 373 | 162 | 2,725.88 |
| 5 Fri | 946 | 104 | 294 | 391 | 157 | 2,800.83 |
| 6 Sat | 951 | 109 | 282 | 372 | 188 | 2,774.29 |
| 7 Sun | 912 | 97 | 289 | 368 | 158 | 2,863.69 |

## 25. How concentrated is revenue? What % of customers account for 50% and 80% of it?

[`queries/25_revenue_concentration.sql`](queries/25_revenue_concentration.sql)

| paying_customers | pct_customers_for_50pct | pct_customers_for_80pct | top_10pct_share |
|---|---|---|---|
| 1243 | 14 | 40.9 | 42.5 |

## 26. Are there any data problems that would make the numbers above wrong?

[`queries/26_data_quality_checks.sql`](queries/26_data_quality_checks.sql)

| check_name | issues | example_ids |
|---|---|---|
| orders with no line items | 1 | 7505 |
| payment amount differs from order total | 3 | 12 235 3491 |
| delivered before shipped | 1 | 1234 |
| delivered orders with no shipment record | 0 |  |
| orders placed before customer signed up | 0 |  |
| items sold below cost after discount | 0 |  |
