# E-commerce Sales and Customer Analysis (SQL)

## Goal
Understand revenue, repeat buying and review scores.

## Data and tools
[Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce),
PostgreSQL, pgAdmin.

## Database design
![ER diagram](Er_Diagram.png)

## Key findings
1. Jan-Aug revenue grew about 141% (R$2.99M in 2017 to R$7.22M
   in 2018), then levelled off during 2018.
2. Health & beauty (9.3%), watches & gifts (8.8%) and
   bed, bath & table (7.7%) led revenue.
3. Only 3% of customers bought more than once.
4. Lapsed big spenders brought 39% of revenue.
5. Late orders averaged 2.27 stars vs 4.29 for on-time orders.

## Recommendations
- Send win-back offers to lapsed big spenders.
- Test a second-order discount after first delivery.
- Reduce late deliveries, especially before November.

Revenue is item price of delivered orders, excluding freight.

## How to run
1. Download the CSV files from Kaggle.
2. In psql, change to the CSV folder and run `olist_setup.sql`.
3. Run the queries in `olist_analysis.sql`.
