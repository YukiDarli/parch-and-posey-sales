# Parch & Posey | What drove sales growth in 2016?

**Hnin Darli** · Diploma in Business Analytics · Power BI, Power Query, DAX and SQL

When annual sales more than doubled, how much came from accounts buying for the first time in the records? And did those buyers come back?

![Sales grew from $5.75 million in 2015 to $12.86 million in 2016. Accounts first observed in 2016 contributed $5.87 million of the increase.](./sales-growth.png)

[Read the one-page brief](./Parch-and-Posey.pdf) · [Inspect the follow-up SQL](./account-growth.sql)

## What the sales team can learn

- **Accounts first seen in 2016 generated 82.6% of net growth.** Those 200 accounts represented 45.6% of total 2016 sales. The distinction matters when deciding how much of next year's revenue might depend on bringing in more buyers.
- **Existing customers also spent more.** Across the 117 accounts that bought in both years, sales rose 29.7%. Another 17 accounts that bought in 2015 recorded no sales in 2016.
- **Early repeat buying stayed high.** Of the 120 accounts first seen from January through September 2016, 117 ordered again within 90 days (97.5%). The comparable figure in 2015 was 36 of 37 (97.3%). The small 2015 group makes the difference hard to interpret.

**Recommendation.** Before expanding the acquisition budget, compare each region's first 90 days of gross profit per new account with the cost of acquiring that account. The order history supports the sales analysis. The budget decision also requires product costs and acquisition spending.

## Original Power BI project

The four report pages explore overall sales, product mix, customer accounts and regional performance. Across the full data period, the Northeast led the four regions with $7.74 million in sales. Standard paper accounted for 52.7% of units and 41.8% of revenue.

The Power Query steps connect to PostgreSQL, standardise column names, convert order timestamps to dates and build a calendar. The model links orders to accounts, sales representatives and regions. A separate web events table records account activity. An account can use several channels, so the analysis does not assign a sale to a channel based on an account match alone.

The model contains ten DAX measures. These three calculate revenue and compare it with the same period a year earlier.

```dax
Total Sales =
SUMX(
    orders,
    [Standard_Amount] + [Gloss_Amount] + [Poster_Amount]
)

Last Year Sales =
CALCULATE(
    [Total Sales],
    SAMEPERIODLASTYEAR('date_dim'[Date])
)

% Growth =
DIVIDE([Total Sales] - [Last Year Sales], [Last Year Sales])
```

## Follow-up analysis in SQL

The waterfall chart and purchase analysis extend the original report. The comparison uses two complete calendar years. The first and last years of the source data cover only part of a year.

| Account history | Accounts | 2015 sales | 2016 sales | Change |
| --- | ---: | ---: | ---: | ---: |
| First recorded purchase in 2016 | 200 | $0.00 | $5,871,893.12 | +$5,871,893.12 |
| Purchased in both years | 117 | $5,392,597.31 | $6,993,024.80 | +$1,600,427.49 |
| Purchased in 2015, inactive in 2016 | 17 | $359,407.63 | $0.00 | -$359,407.63 |
| **Total** | **334 distinct** | **$5,752,004.94** | **$12,864,917.92** | **+$7,112,912.98** |

### Data and validation

- The Power BI model contains 6,912 order rows from 4 December 2013 to 2 January 2017. Of the 351 accounts in the account table, 350 appear in the orders. Each order ID is unique. Product amounts add up to each recorded order total to the cent.
- The queries use positive sales. This excludes 20 zero-value rows. “First recorded” refers to the available history. Customers may have made earlier purchases outside this period.
- For repeat purchases, the denominator includes buyers first observed in January through September of each year. This gives everyone 90 days of follow-up. A return on days 1 through 90 counts once per account.
- The [SQLite queries](./account-growth.sql) use an `orders` table with `account_id`, `occurred_at` (ISO date) and `total_amt_usd`. The first query reconciles the change in revenue to the cent. The second calculates the repeat purchase rates.

### Try the SQL with sample data

The original Power BI file contains account contacts and database connection details. This repository shares aggregate results and a separate [fictional example](./example-orders.sql) to demonstrate the calculations.

Open a fresh SQLite database and run `example-orders.sql` followed by `account-growth.sql` in the same session. In the SQLite command line, from the project directory, run the following commands.

```text
.read example-orders.sql
.read account-growth.sql
```

In the example, sales rise from $150 to $400. Accounts first seen in 2016 contribute $200 of the $250 increase. One customer returns after skipping a year. The second query shows a 90-day repeat rate of 50% in 2015 (1 of 2) and 100% in 2016 (1 of 1). The small example tests the calculation. The full case study uses the original order history.
