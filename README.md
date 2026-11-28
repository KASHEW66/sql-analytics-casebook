# sql-analytics-casebook

26 business questions about an online electronics and lifestyle store, each answered with
one SQL query and each checked by an automated test against an independent pandas
calculation.

The queries cover what comes up in analytics work and SQL interviews: window functions
(`LAG`, `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, running sums, moving averages), CTEs,
self joins, conditional aggregation, cohort and RFM analysis, percentiles without built-in
percentile functions, and data quality checks.

All results are in **[RESULTS.md](RESULTS.md)**.

## The data model

```
customers ─┐
           ├─< orders ─┬─< order_items >── products >── categories
           │           ├─< payments
           │           └── shipments
           └─< reviews >── products
```

| Table | Rows | Notes |
|---|---|---|
| customers | 1,500 | signup date, city, state |
| products | 36 | list price and unit cost, 8 categories |
| orders | 7,505 | channel (web / app / marketplace), status |
| order_items | ~16,000 | quantity, price charged, discount |
| payments | ~7,100 | UPI, card, COD, wallet, netbanking |
| shipments | ~6,900 | 4 carriers, shipped/delivered timestamps |
| reviews | ~2,500 | 1–5 stars |

`order_totals` is a view that works out gross, discount, net and cost per order once, so
the queries don't repeat that arithmetic. Revenue means **shipped or delivered** orders.
Cancelled, returned and not-yet-shipped orders are excluded.

The data is synthetic (`casebook/seed.py`, fixed random seed) but built to behave like a
real store: a festive-season spike in October and November, a heavy-tailed customer base,
products that sell in pairs, carriers with different speeds, more cancellations on the
marketplace channel, and a few planted data errors for query 26 to catch.

## Queries

| # | Question | Techniques |
|---|---|---|
| 01 | Monthly revenue and average order value | aggregate over a view |
| 02 | Month-over-month and year-over-year growth | `LAG`, named `WINDOW` |
| 03 | Year-to-date running total and 7-day moving average | `SUM/AVG OVER` with frames, `PARTITION BY` |
| 04 | Top 10 products, ranked by revenue and by units | `RANK` |
| 05 | Best seller in each category | `ROW_NUMBER` per partition |
| 06 | Category share of revenue per year | `SUM() OVER (PARTITION BY)` |
| 07 | Top 20 customers by lifetime value | joins, date arithmetic |
| 08 | Repeat purchase rate and order-count buckets | `CASE` bucketing, scalar subqueries |
| 09 | Days between a customer's orders (median, quartiles) | `LAG` per customer, percentiles via `ROW_NUMBER` |
| 10 | Revenue from new vs returning customers | first-order CTE, conditional sums |
| 11 | Monthly cohort retention | month arithmetic, `COUNT(DISTINCT CASE …)` |
| 12 | RFM segmentation | `NTILE(4)`, rule-based labels |
| 13 | Win-back list: good customers gone quiet | `HAVING`, reference date |
| 14 | Products bought together, with lift | self join on `order_items` |
| 15 | Basket size by channel | `UNION ALL` total row |
| 16 | Gross margin by category | revenue minus cost |
| 17 | Effect of discount depth on margin | `CASE` bands |
| 18 | Payment method mix by quarter | pivot with conditional aggregation |
| 19 | Delivery time per carrier: median and p90 | percentiles without `PERCENTILE_CONT` |
| 20 | Late-delivery rate by state | boolean sums, `HAVING` |
| 21 | Cancellation and return rates by channel | |
| 22 | Ratings vs sales for well-reviewed products | two CTEs joined |
| 23 | Top 3 customers in each state | `DENSE_RANK` |
| 24 | Orders by weekday and time of day | `strftime` |
| 25 | Revenue concentration (customers needed for 50% / 80%) | cumulative share |
| 26 | Data quality checks | `NOT EXISTS`, anti-joins, `UNION ALL` |

## A few findings

From [RESULTS.md](RESULTS.md):

- October and November revenue is nearly double a normal month.
- 14% of customers bring in half the revenue, and 41% bring in 80%.
- India Post's median delivery is 5.9 days versus 2.0 for BlueDart, and 64% of its
  deliveries take more than 5 days.
- The marketplace channel cancels 11% of orders, against about 7% for the app and web.
- Discounts of 21%+ cut line margin from 58% to 41%, while units per line barely move.
- Yoga mat and resistance bands are bought together 6× more often than chance.
- Query 26 finds the order with no items, the three overcharged payments and the delivery
  dated before its shipment that were planted in the seed data.

## Running it

Only the Python standard library is needed to build and query the database. pandas and
pytest are used for the tests.

```bash
git clone https://github.com/KASHEW66/sql-analytics-casebook.git
cd sql-analytics-casebook
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

python -m casebook.seed                      # builds data/shop.db
python -m casebook.runner list
python -m casebook.runner run 11             # by number
python -m casebook.runner run carrier        # or by part of the name
python -m casebook.runner run 13 --csv winback.csv
python -m casebook.runner report             # regenerate RESULTS.md
```

The queries are plain SQL files, so they also work in DB Browser for SQLite, DBeaver or the
`sqlite3` shell. The runner opens the database read-only.

## Tests

```bash
pytest
```

The test suite builds a fresh database with a different seed and then:

- runs every query and checks it returns rows
- recomputes the answer to most queries in pandas from the raw tables and compares them
  (monthly revenue, top products, best seller per category, repeat rate, median gap between
  orders, pair counts and lift, margins, revenue concentration...)
- checks invariants: shares sum to 100%, new + returning revenue = total, every buyer lands
  in exactly one RFM segment, p50 ≤ p90
- checks that query 26 finds exactly the planted problems
- covers the runner CLI and the read-only connection

## Project structure

```
sql-analytics-casebook/
├── schema/schema.sql      # tables, indexes, order_totals view
├── queries/               # 01_… to 26_….sql, each starting with "-- Question:"
├── casebook/
│   ├── seed.py            # builds data/shop.db
│   └── runner.py          # list / run / report
├── tests/test_queries.py
└── RESULTS.md
```

## Possible improvements

- PostgreSQL versions of the queries that use `PERCENTILE_CONT` and `FILTER (WHERE …)`
- `EXPLAIN QUERY PLAN` notes on which indexes each query uses
- A few more involved questions, like sessionisation and funnel conversion with event data

## License

MIT
