-- Follow-up to the Power BI report. Tested with SQLite.
-- Input: orders, one row per order, with account_id, occurred_at (ISO date)
-- and total_amt_usd. Use all available dates so earlier buyers are identifiable.
-- Convert each order to whole cents before adding up its value.

-- 1. Reconcile the year-over-year change in sales by account history.
WITH purchases AS (
    SELECT account_id,
           date(occurred_at) AS purchased,
           CAST(round(total_amt_usd * 100) AS INTEGER) AS cents
    FROM orders
    WHERE total_amt_usd > 0
),
annual AS (
    SELECT account_id,
           min(purchased) AS first_seen,
           sum(CASE WHEN purchased BETWEEN '2015-01-01' AND '2015-12-31'
                    THEN cents ELSE 0 END) AS sales15,
           sum(CASE WHEN purchased BETWEEN '2016-01-01' AND '2016-12-31'
                    THEN cents ELSE 0 END) AS sales16
    FROM purchases
    GROUP BY account_id
),
classified AS (
    SELECT *,
           CASE WHEN first_seen >= '2016-01-01' THEN 'First recorded in 2016'
                WHEN sales15 > 0 AND sales16 > 0 THEN 'Active in both years'
                WHEN sales15 > 0 THEN 'Inactive in 2016'
                ELSE 'Returned after skipping 2015' END AS account_group
    FROM annual
    WHERE sales15 + sales16 > 0
)
SELECT account_group, count(*) AS accounts,
       sum(sales15) / 100.0 AS sales_2015_usd,
       sum(sales16) / 100.0 AS sales_2016_usd,
       sum(sales16 - sales15) / 100.0 AS change_usd,
       round(100.0 * sum(sales16 - sales15) /
             nullif(sum(sum(sales16 - sales15)) OVER (), 0), 1) AS pct_net_growth
FROM classified
GROUP BY account_group
ORDER BY change_usd DESC;

-- 2. For first purchases in January-September of each year, measure
-- another purchase 1-90 days later. Count a buyer at most once.
-- Both cohorts have a full observation window through the end of their year.
WITH days AS (
    SELECT DISTINCT account_id, date(occurred_at) AS purchased
    FROM orders
    WHERE total_amt_usd > 0
),
first_purchase AS (
    SELECT account_id, min(purchased) AS first_seen
    FROM days
    GROUP BY account_id
),
follow_up AS (
    SELECT f.account_id, strftime('%Y', f.first_seen) AS cohort_year,
           max(CASE WHEN d.purchased > f.first_seen
                     AND d.purchased <= date(f.first_seen, '+90 days')
                    THEN 1 ELSE 0 END) AS bought_again
    FROM first_purchase AS f
    JOIN days AS d ON f.account_id = d.account_id
    WHERE strftime('%Y', f.first_seen) IN ('2015', '2016')
      AND strftime('%m', f.first_seen) BETWEEN '01' AND '09'
    GROUP BY f.account_id, f.first_seen
)
SELECT cohort_year, count(*) AS eligible_accounts,
       sum(bought_again) AS repeat_accounts,
       round(100.0 * avg(bought_again), 1) AS repeat_rate_pct
FROM follow_up
GROUP BY cohort_year
ORDER BY cohort_year;
