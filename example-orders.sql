-- Fictional records to demonstrate the query logic in a fresh SQLite database.
-- These amounts and account IDs are unrelated to the Power BI file.
CREATE TABLE orders (
    account_id TEXT NOT NULL,
    occurred_at TEXT NOT NULL,
    total_amt_usd NUMERIC NOT NULL
);
INSERT INTO orders (account_id, occurred_at, total_amt_usd) VALUES
    ('A', '2015-01-01',  70),
    ('A', '2015-04-01',  30), -- repeat on day 90
    ('A', '2016-02-01', 150),
    ('B', '2015-02-01',  50), -- inactive in 2016
    ('C', '2015-03-01',   0), -- a zero-value row does not count as a purchase
    ('C', '2016-02-02', 100),
    ('C', '2016-02-03',  20),
    ('D', '2016-10-15',  80), -- outside the repeat-rate comparison
    ('E', '2014-07-01',  75),
    ('E', '2016-01-01',  50); -- returned after skipping 2015
