"""Each query is checked against the same answer computed independently in pandas.

If a JOIN double counts or a filter is missing, the two sides disagree.
"""
import sqlite3

import pandas as pd
import pytest

from casebook import runner
from casebook.seed import build

COUNTED = ("shipped", "delivered")


@pytest.fixture(scope="session")
def db_path(tmp_path_factory):
    path = tmp_path_factory.mktemp("db") / "shop.db"
    build(path, seed=7)
    return path


@pytest.fixture(scope="session")
def conn(db_path):
    c = sqlite3.connect(db_path)
    yield c
    c.close()


@pytest.fixture(scope="session")
def frames(conn):
    t = {name: pd.read_sql(f"SELECT * FROM {name}", conn)
         for name in ["customers", "products", "categories", "orders", "order_items", "payments", "shipments"]}
    lines = t["order_items"].merge(t["orders"], on="order_id").merge(t["products"], on="product_id")
    lines["net"] = lines["quantity"] * lines["unit_price"] * (1 - lines["discount"])
    lines["cost"] = lines["quantity"] * lines["unit_cost"]
    lines["month"] = lines["ordered_at"].str[:7]
    t["lines"] = lines
    t["sold"] = lines[lines["status"].isin(COUNTED)]
    return t


def run(conn, key):
    columns, rows = runner.execute(conn, runner.find(key))
    return pd.DataFrame(rows, columns=columns)


def test_every_query_runs_and_returns_rows(conn):
    queries = runner.all_queries()
    assert len(queries) >= 25
    for q in queries:
        columns, rows = runner.execute(conn, q)
        assert columns, q.path.name
        assert rows, f"{q.path.name} returned nothing"


def test_every_query_has_a_question(conn):
    for q in runner.all_queries():
        assert "-- Question:" in q.sql, q.path.name


def test_01_monthly_revenue(conn, frames):
    got = run(conn, "01").set_index("order_month")
    sold = frames["sold"]
    expected = sold.groupby("month")["net"].sum().round(2)
    pd.testing.assert_series_equal(got["revenue"], expected, check_names=False, atol=0.05)
    assert got["orders"].sum() == sold["order_id"].nunique()


def test_02_growth_matches_pct_change(conn):
    got = run(conn, "02")
    expected = (got["revenue"].pct_change() * 100).round(1)
    assert got["mom_pct"].iloc[1:].tolist() == pytest.approx(expected.iloc[1:].tolist(), abs=0.11)
    assert got["yoy_pct"].iloc[:12].isna().all()
    assert got["yoy_pct"].iloc[12:].notna().all()


def test_03_ytd_resets_each_year(conn):
    got = run(conn, "03")
    first_2025 = got[got["order_date"].str.startswith("2025")].iloc[0]
    assert first_2025["year_to_date"] == pytest.approx(first_2025["revenue"])
    assert got["year_to_date"].iloc[-1] == pytest.approx(
        got[got["order_date"].str.startswith("2025")]["revenue"].sum(), rel=1e-6)


def test_04_top_products(conn, frames):
    got = run(conn, "04")
    expected = frames["sold"].groupby("name")["net"].sum().sort_values(ascending=False).head(10)
    assert got["name"].tolist() == expected.index.tolist()
    assert got["revenue"].tolist() == pytest.approx(expected.round(2).tolist(), abs=0.05)


def test_05_one_best_seller_per_category(conn, frames):
    got = run(conn, "05")
    sold = frames["sold"].merge(frames["categories"].rename(columns={"name": "category"}), on="category_id")
    per = sold.groupby(["category", "name"])["net"].sum().reset_index()
    best = per.loc[per.groupby("category")["net"].idxmax()].set_index("category")["name"]
    assert len(got) == frames["categories"].shape[0]
    assert dict(zip(got["category"], got["product"])) == best.to_dict()


def test_06_shares_sum_to_100(conn):
    got = run(conn, "06")
    for _, g in got.groupby("year"):
        assert g["pct_of_year"].sum() == pytest.approx(100, abs=0.5)


def test_08_repeat_rate(conn, frames):
    got = run(conn, "08")
    per_customer = frames["sold"].groupby("customer_id")["order_id"].nunique()
    assert got["customers"].sum() == len(per_customer)
    assert got["repeat_rate_pct"].iloc[0] == pytest.approx(100 * (per_customer >= 2).mean(), abs=0.06)


def test_09_median_gap(conn, frames):
    got = run(conn, "09").iloc[0]
    orders = frames["sold"].drop_duplicates("order_id").sort_values("ordered_at")
    dates = pd.to_datetime(orders["ordered_at"].str[:10])
    gaps = dates.groupby(orders["customer_id"]).diff().dt.days.dropna()
    assert got["repeat_orders"] == len(gaps)
    assert got["avg_gap_days"] == pytest.approx(gaps.mean(), abs=0.06)
    assert abs(got["median_gap_days"] - gaps.median()) <= 1


def test_10_new_plus_returning_equals_total(conn):
    monthly = run(conn, "01").set_index("order_month")["revenue"]
    got = run(conn, "10").set_index("order_month")
    total = got["new_revenue"] + got["returning_revenue"]
    assert total.tolist() == pytest.approx(monthly.tolist(), abs=0.1)


def test_11_cohort_sizes_add_up(conn, frames):
    got = run(conn, "11")
    assert got["cohort_size"].sum() == frames["sold"]["customer_id"].nunique()
    assert got[["m1_pct", "m2_pct", "m3_pct"]].max().max() <= 100


def test_12_every_buyer_in_one_segment(conn, frames):
    got = run(conn, "12")
    assert got["customers"].sum() == frames["sold"]["customer_id"].nunique()
    assert got["pct_revenue"].sum() == pytest.approx(100, abs=0.3)


def test_13_lapsed_customers_rule(conn):
    got = run(conn, "13")
    assert (got["orders"] >= 3).all()
    assert (got["days_since"] > 90).all()


def test_14_pair_counts(conn, frames):
    got = run(conn, "14").iloc[0]
    sold = frames["sold"]
    a = set(sold.loc[sold["name"] == got["product_a"], "order_id"])
    b = set(sold.loc[sold["name"] == got["product_b"], "order_id"])
    assert got["together"] == len(a & b)
    n = sold["order_id"].nunique()
    assert got["lift"] == pytest.approx(len(a & b) * n / (len(a) * len(b)), abs=0.01)


def test_16_margin(conn, frames):
    got = run(conn, "16")
    sold = frames["sold"]
    assert got["gross_margin"].sum() == pytest.approx((sold["net"] - sold["cost"]).sum(), abs=1)


def test_18_payment_mix_rows_sum_to_100(conn):
    got = run(conn, "18")
    pct = got[[c for c in got.columns if c.endswith("_pct")]].sum(axis=1)
    assert pct.tolist() == pytest.approx([100] * len(got), abs=0.3)


def test_19_carrier_percentiles_ordered(conn, frames):
    got = run(conn, "19")
    assert (got["median_days"] <= got["p90_days"]).all()
    ship = frames["shipments"].dropna(subset=["delivered_at"])
    ship = ship[ship["delivered_at"] > ship["shipped_at"]]
    assert got["deliveries"].sum() == len(ship)


def test_21_channels_cover_all_orders(conn, frames):
    got = run(conn, "21")
    with_items = frames["order_items"]["order_id"].nunique()
    assert got["orders"].sum() == with_items


def test_25_concentration(conn, frames):
    got = run(conn, "25").iloc[0]
    spend = frames["sold"].groupby("customer_id")["net"].sum().sort_values(ascending=False)
    share = spend.cumsum() / spend.sum()
    first_80 = (share >= 0.8).idxmax()
    rank = spend.index.get_loc(first_80) + 1
    assert got["pct_customers_for_80pct"] == pytest.approx(100 * rank / len(spend), abs=0.06)


def test_26_finds_planted_problems(conn):
    got = run(conn, "26").set_index("check_name")["issues"]
    assert got["orders with no line items"] == 1
    assert got["payment amount differs from order total"] == 3
    assert got["delivered before shipped"] == 1
    assert got["orders placed before customer signed up"] == 0


def test_runner_lookup():
    assert runner.find("7").number == "07"
    assert runner.find("cohort").slug == "cohort_retention"
    with pytest.raises(LookupError):
        runner.find("nothing_like_this")
    with pytest.raises(LookupError, match="several"):
        runner.find("revenue")


def test_runner_cli(db_path, tmp_path, capsys):
    out_csv = tmp_path / "r.csv"
    assert runner.main(["--db", str(db_path), "run", "19", "--csv", str(out_csv)]) == 0
    assert "BlueDart" in capsys.readouterr().out
    assert out_csv.read_text().startswith("carrier,")
    assert runner.main(["--db", str(tmp_path / "missing.db"), "run", "1"]) == 1


def test_database_is_opened_read_only(db_path):
    conn = runner.connect(db_path)
    with pytest.raises(sqlite3.OperationalError):
        conn.execute("DELETE FROM orders")
