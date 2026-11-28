PRAGMA foreign_keys = ON;

CREATE TABLE customers (
    customer_id  INTEGER PRIMARY KEY,
    full_name    TEXT NOT NULL,
    email        TEXT NOT NULL UNIQUE,
    city         TEXT NOT NULL,
    state        TEXT NOT NULL,
    signup_date  TEXT NOT NULL                 -- YYYY-MM-DD
);

CREATE TABLE categories (
    category_id  INTEGER PRIMARY KEY,
    name         TEXT NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    category_id  INTEGER NOT NULL REFERENCES categories(category_id),
    name         TEXT NOT NULL,
    list_price   NUMERIC NOT NULL CHECK (list_price > 0),
    unit_cost    NUMERIC NOT NULL CHECK (unit_cost > 0)
);

CREATE TABLE orders (
    order_id     INTEGER PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES customers(customer_id),
    ordered_at   TEXT NOT NULL,                -- YYYY-MM-DD HH:MM:SS
    channel      TEXT NOT NULL CHECK (channel IN ('web', 'app', 'marketplace')),
    status       TEXT NOT NULL CHECK (status IN ('placed', 'shipped', 'delivered', 'cancelled', 'returned'))
);

CREATE TABLE order_items (
    order_id     INTEGER NOT NULL REFERENCES orders(order_id),
    product_id   INTEGER NOT NULL REFERENCES products(product_id),
    quantity     INTEGER NOT NULL CHECK (quantity > 0),
    unit_price   NUMERIC NOT NULL,
    discount     NUMERIC NOT NULL DEFAULT 0 CHECK (discount >= 0 AND discount < 1),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE payments (
    payment_id   INTEGER PRIMARY KEY,
    order_id     INTEGER NOT NULL REFERENCES orders(order_id),
    method       TEXT NOT NULL CHECK (method IN ('upi', 'card', 'netbanking', 'cod', 'wallet')),
    amount       NUMERIC NOT NULL,
    paid_at      TEXT NOT NULL
);

CREATE TABLE shipments (
    order_id     INTEGER PRIMARY KEY REFERENCES orders(order_id),
    carrier      TEXT NOT NULL,
    shipped_at   TEXT NOT NULL,
    delivered_at TEXT                          -- NULL while in transit
);

CREATE TABLE reviews (
    review_id    INTEGER PRIMARY KEY,
    product_id   INTEGER NOT NULL REFERENCES products(product_id),
    customer_id  INTEGER NOT NULL REFERENCES customers(customer_id),
    rating       INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    reviewed_at  TEXT NOT NULL
);

CREATE INDEX idx_orders_customer ON orders (customer_id, ordered_at);
CREATE INDEX idx_orders_date ON orders (ordered_at);
CREATE INDEX idx_items_product ON order_items (product_id);

-- One row per order with its money columns worked out once, so queries don't repeat the arithmetic.
-- "Counted" orders are the ones that turned into revenue: shipped or delivered.
CREATE VIEW order_totals AS
SELECT
    o.order_id,
    o.customer_id,
    o.ordered_at,
    date(o.ordered_at)                                         AS order_date,
    strftime('%Y-%m', o.ordered_at)                            AS order_month,
    o.channel,
    o.status,
    o.status IN ('shipped', 'delivered')                       AS counted,
    SUM(oi.quantity)                                           AS units,
    ROUND(SUM(oi.quantity * oi.unit_price), 2)                 AS gross,
    ROUND(SUM(oi.quantity * oi.unit_price * oi.discount), 2)   AS discount,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net,
    ROUND(SUM(oi.quantity * p.unit_cost), 2)                   AS cost
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
GROUP BY o.order_id;
