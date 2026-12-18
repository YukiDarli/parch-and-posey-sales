# Parch & Posey | Sales and customer analysis

**Diploma in Business Analytics** · Project 3 · Data Visualization

**Completed 6 August 2023** · **Grade 45/50 (90%)**

I built a four-page Power BI report for Parch & Posey, a paper retailer. The sales team wanted to understand which products sold best, how customer spending changed and which regions generated the most revenue.

The report covers **6,912 orders** from 4 December 2013 to 2 January 2017. Standard paper made up **52.7% of units sold** and **41.8% of revenue**. That difference is why the report compares both units and revenue.

[View the database diagram](#database-diagram) · [Explore the later SQL analysis](#what-drove-sales-growth-in-2016)

## Original Power BI report

| Page | What the sales team can see |
| --- | --- |
| 1. Overview | Total sales of $23.14 million across 3.68 million units, with the sales trend by year and revenue split by product. |
| 2. Product Analysis | How standard, gloss and poster paper compare by sales value and share of units sold over time. |
| 3. Accounts Analysis | How the top ten accounts performed against the previous year, with order quantities and sales growth. |
| 4. Regional Performance | How sales varied across four regions and their representatives. The Northeast led with $7.74 million. |

## Database diagram

The course provided this entity relationship diagram (ERD) for the five PostgreSQL source tables.

![Parch & Posey ERD. Orders and web events link to accounts. Each account links to a sales representative and each representative to a region.](./erd.jpg)

An account can have many orders and many web events. Joining the two on account ID alone could count the same order multiple times. The Power BI model keeps those tables separate and connects each to the accounts table.

### Date dimension and DAX

I used Power Query to standardise column names, convert order timestamps to dates and create a separate calendar table (`date_dim`) in Power BI. I linked its `Date` column to `orders[occurred_at]` so each selected period could be compared with the same period a year earlier.

The report uses ten DAX measures. These three calculate sales, prior-year sales and percentage growth.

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

## What drove sales growth in 2016?

**Portfolio follow-up · December 2026**  
The SQL analysis, waterfall chart and one-page brief extend the 2023 coursework. They use the same order history and compare 2015 with 2016, the last two complete calendar years available.

![Sales grew from $5.75 million in 2015 to $12.86 million in 2016. Accounts first observed in 2016 contributed $5.87 million of the increase.](./sales-growth.png)

[Read the one-page brief](./Parch-and-Posey.pdf) · [Inspect the follow-up SQL](./account-growth.sql)

- **Accounts first seen in 2016 generated 82.6% of net growth.** Those 200 accounts represented 45.6% of total 2016 sales.
- **Existing customers also spent more.** Across the 117 accounts that bought in both years, sales rose 29.7%. Another 17 accounts that bought in 2015 recorded no sales in 2016.
- **Early repeat buying stayed high.** Of the 120 accounts first seen from January through September 2016, 117 ordered again within 90 days (97.5%). The comparable figure in 2015 was 36 of 37 (97.3%). The small 2015 group makes the difference hard to interpret.

**Recommendation.** Before expanding the acquisition budget, compare each region's first 90 days of gross profit per new account with the cost of acquiring that account. The budget decision requires product costs and acquisition spending alongside sales data.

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

The repository shares aggregate results and a separate [fictional example](./example-orders.sql) so the queries can be tested without access to the course database.

Open a fresh SQLite database and run `example-orders.sql` followed by `account-growth.sql` in the same session. In the SQLite command line, from the project directory, run the following commands.

```text
.read example-orders.sql
.read account-growth.sql
```

In the example, sales rise from $150 to $400. Accounts first seen in 2016 contribute $200 of the $250 increase. One customer returns after skipping a year. The second query shows a 90-day repeat rate of 50% in 2015 (1 of 2) and 100% in 2016 (1 of 1). The small example tests the calculation. The full case study uses the original order history.
