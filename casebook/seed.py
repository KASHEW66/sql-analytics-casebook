"""Build the sample database: ~1,500 customers and ~7,000 orders over two years.

The data is synthetic but has the shape real store data has: repeat buyers, a festive
season, products bought together, slow carriers, the odd cancellation and a few
deliberate data quality problems for the last query to find.
"""
import argparse
import random
import sqlite3
from datetime import date, datetime, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = ROOT / "schema" / "schema.sql"

FIRST = ["Aarav", "Vivaan", "Aditya", "Ananya", "Diya", "Ishaan", "Kavya", "Meera", "Rohan", "Saanvi",
         "Arjun", "Priya", "Rahul", "Neha", "Karan", "Pooja", "Siddharth", "Tanvi", "Varun", "Zoya",
         "Farhan", "Nisha", "Harpreet", "Lakshmi", "Joseph", "Fatima", "Manoj", "Sneha", "Vikram", "Aisha"]
LAST = ["Sharma", "Verma", "Iyer", "Nair", "Reddy", "Patel", "Shah", "Gupta", "Singh", "Khan", "Das",
        "Menon", "Joshi", "Kulkarni", "Banerjee", "Fernandes", "Chopra", "Rao", "Mishra", "Pillai"]
CITIES = [("Mumbai", "MH"), ("Pune", "MH"), ("Bengaluru", "KA"), ("Mysuru", "KA"), ("Chennai", "TN"),
          ("Coimbatore", "TN"), ("Delhi", "DL"), ("Hyderabad", "TG"), ("Kolkata", "WB"), ("Ahmedabad", "GJ"),
          ("Jaipur", "RJ"), ("Kochi", "KL"), ("Lucknow", "UP"), ("Chandigarh", "CH"), ("Guwahati", "AS")]

CATALOG = {
    "Mobile Accessories": [("Phone Case", 499, 140), ("Tempered Glass", 299, 45), ("Fast Charger 33W", 1299, 520),
                           ("USB-C Cable 1m", 399, 90), ("Wireless Charger", 1999, 820)],
    "Audio": [("Wired Earphones", 699, 210), ("TWS Earbuds", 2499, 1150), ("Neckband", 1499, 600),
              ("Bluetooth Speaker", 3299, 1700), ("Over-ear Headphones", 4999, 2600)],
    "Computer Accessories": [("Wireless Mouse", 799, 300), ("Mechanical Keyboard", 3999, 2100),
                             ("Laptop Stand", 1499, 520), ("USB Hub", 1199, 430), ("Webcam 1080p", 2799, 1350)],
    "Home": [("LED Desk Lamp", 1299, 520), ("Smart Plug", 999, 410), ("Extension Board", 699, 260),
             ("Wall Clock", 899, 280)],
    "Kitchen": [("Electric Kettle", 1399, 650), ("Steel Bottle 1L", 599, 190), ("Lunch Box Set", 899, 330),
                ("Mixer Jar", 1199, 480), ("Coffee Grinder", 2199, 1100)],
    "Fitness": [("Yoga Mat", 899, 300), ("Resistance Bands", 599, 160), ("Dumbbells 5kg Pair", 1999, 1050),
                ("Skipping Rope", 299, 70), ("Fitness Band", 2999, 1450)],
    "Stationery": [("Notebook Pack", 349, 110), ("Gel Pen Set", 249, 70), ("Desk Organizer", 699, 240),
                   ("Sticky Notes", 149, 35)],
    "Personal Care": [("Beard Trimmer", 1799, 820), ("Hair Dryer", 1499, 700), ("Electric Toothbrush", 2299, 1050)],
}
# items people tend to buy together
PAIRS = [("Phone Case", "Tempered Glass"), ("Fast Charger 33W", "USB-C Cable 1m"),
         ("Wireless Mouse", "Laptop Stand"), ("Yoga Mat", "Resistance Bands"), ("Mechanical Keyboard", "Wireless Mouse")]
CARRIERS = {"BlueDart": (2, 1), "Delhivery": (3, 1.5), "Ecom Express": (4, 2), "India Post": (6, 3)}
SEASON = {1: 0.9, 2: 0.8, 3: 0.85, 4: 0.85, 5: 0.9, 6: 0.85, 7: 0.9, 8: 1.0, 9: 1.05, 10: 1.6, 11: 1.5, 12: 1.15}


def build(db_path, seed=2024, start=date(2024, 1, 1), end=date(2025, 12, 31)):
    rng = random.Random(seed)
    db_path = Path(db_path)
    if db_path.exists():
        db_path.unlink()
    db = sqlite3.connect(db_path)
    db.executescript(SCHEMA.read_text())

    # catalogue
    products = []
    for cat_id, (cat, items) in enumerate(CATALOG.items(), start=1):
        db.execute("INSERT INTO categories VALUES (?, ?)", (cat_id, cat))
        for name, price, cost in items:
            pid = len(products) + 1
            products.append({"id": pid, "name": name, "price": price, "cost": cost, "cat": cat_id,
                             "weight": rng.uniform(0.3, 1.5) * (2.0 if price < 1000 else 1.0)})
            db.execute("INSERT INTO products VALUES (?, ?, ?, ?, ?)", (pid, cat_id, name, price, cost))
    by_name = {p["name"]: p for p in products}
    weights = [p["weight"] for p in products]

    # customers sign up over the period; a few were already around before it
    days = (end - start).days
    customers = []
    for cid in range(1, 1501):
        first, last = rng.choice(FIRST), rng.choice(LAST)
        city, state = rng.choice(CITIES)
        signup = start + timedelta(days=int(days * rng.random() ** 1.3)) if cid > 200 else start
        activity = rng.paretovariate(1.8)
        customers.append((cid, signup, activity))
        db.execute("INSERT INTO customers VALUES (?, ?, ?, ?, ?, ?)",
                   (cid, f"{first} {last}", f"{first.lower()}.{last.lower()}{cid}@example.com", city, state,
                    signup.isoformat()))

    order_id = 0
    payment_id = 0
    for d in range(days + 1):
        day = start + timedelta(days=d)
        n = int(rng.gauss(9, 2) * SEASON[day.month] * (1 + 0.3 * d / days))
        eligible = [c for c in customers if c[1] <= day]
        cw = [c[2] for c in eligible]
        for _ in range(max(n, 0)):
            cid = rng.choices(eligible, weights=cw)[0][0]
            order_id += 1
            ts = datetime.combine(day, datetime.min.time()) + timedelta(
                minutes=int(rng.triangular(7 * 60, 24 * 60 - 1, 21 * 60)))
            channel = rng.choices(["web", "app", "marketplace"], [0.35, 0.45, 0.2])[0]
            status = rng.choices(["delivered", "cancelled", "returned"],
                                 [0.88, 0.07 if channel != "marketplace" else 0.12, 0.05])[0]
            if (end - day).days < 6 and status == "delivered":
                status = rng.choice(["placed", "shipped", "delivered"])

            chosen = rng.choices(products, weights=weights, k=rng.choices([1, 2, 3, 4], [0.55, 0.28, 0.12, 0.05])[0])
            if rng.random() < 0.25:
                a, b = rng.choice(PAIRS)
                chosen += [by_name[a], by_name[b]]
            lines = {}
            for p in chosen:
                if p["id"] not in lines:
                    festive = day.month in (10, 11) and rng.random() < 0.5
                    disc = rng.choice([0.1, 0.2, 0.3]) if festive else (0.05 if rng.random() < 0.15 else 0)
                    lines[p["id"]] = [order_id, p["id"], rng.choices([1, 2, 3], [0.85, 0.12, 0.03])[0],
                                      p["price"], disc]

            db.execute("INSERT INTO orders VALUES (?, ?, ?, ?, ?)",
                       (order_id, cid, ts.strftime("%Y-%m-%d %H:%M:%S"), channel, status))
            db.executemany("INSERT INTO order_items VALUES (?, ?, ?, ?, ?)", lines.values())
            total = round(sum(q * pr * (1 - ds) for _, _, q, pr, ds in lines.values()), 2)

            if status != "cancelled" or rng.random() < 0.3:
                payment_id += 1
                method = rng.choices(["upi", "card", "netbanking", "cod", "wallet"], [0.45, 0.22, 0.06, 0.2, 0.07])[0]
                db.execute("INSERT INTO payments VALUES (?, ?, ?, ?, ?)",
                           (payment_id, order_id, method, total, ts.strftime("%Y-%m-%d %H:%M:%S")))

            if status in ("shipped", "delivered", "returned"):
                carrier = rng.choices(list(CARRIERS), [0.3, 0.35, 0.2, 0.15])[0]
                mean, sd = CARRIERS[carrier]
                shipped = ts + timedelta(hours=rng.uniform(6, 40))
                delivered = shipped + timedelta(days=max(1, rng.gauss(mean, sd)))
                db.execute("INSERT INTO shipments VALUES (?, ?, ?, ?)", (
                    order_id, carrier, shipped.strftime("%Y-%m-%d %H:%M:%S"),
                    None if status == "shipped" else delivered.strftime("%Y-%m-%d %H:%M:%S")))
                if status == "delivered" and rng.random() < 0.18:
                    for pid in lines:
                        base = 4.3 if products[pid - 1]["price"] < 2500 else 3.9
                        if carrier == "India Post":
                            base -= 0.4
                        rating = min(5, max(1, round(rng.gauss(base, 0.9))))
                        db.execute("INSERT INTO reviews (product_id, customer_id, rating, reviewed_at)"
                                   " VALUES (?, ?, ?, ?)",
                                   (pid, cid, rating, (delivered + timedelta(days=rng.randint(1, 10))).strftime("%Y-%m-%d")))

    # deliberate data problems for 26_data_quality_checks.sql
    db.execute("INSERT INTO orders VALUES (?, ?, ?, 'web', 'delivered')",
               (order_id + 1, 1, f"{end.isoformat()} 10:00:00"))                   # order with no items
    db.execute("UPDATE payments SET amount = amount + 500 WHERE payment_id IN (11, 222, 3333)")  # overcharged
    db.execute("UPDATE shipments SET delivered_at = datetime(shipped_at, '-1 day') WHERE order_id = 1234")

    db.commit()
    db.close()
    return order_id


def main():
    parser = argparse.ArgumentParser(description="Create the casebook sample database")
    parser.add_argument("--db", default=str(ROOT / "data" / "shop.db"))
    parser.add_argument("--seed", type=int, default=2024)
    args = parser.parse_args()
    Path(args.db).parent.mkdir(parents=True, exist_ok=True)
    n = build(args.db, args.seed)
    print(f"built {args.db} with {n:,} orders")


if __name__ == "__main__":
    main()
