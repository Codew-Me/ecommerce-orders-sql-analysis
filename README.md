# E-Commerce Orders Analysis (SQL)

## Question
How is a Brazilian online marketplace performing, and what affects customer satisfaction?

## Dataset
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) – about 99,000 orders placed between 2016 and 2018, stored in 8 related tables (orders, order items, customers, products, sellers, payments, reviews, category names).

## Tools
PostgreSQL (joins, grouping, CASE, date functions, a CTE), Python/Matplotlib for the README charts

## Project Files
| File | What it contains |
|---|---|
| `sql/01_create_tables.sql` | Creates the 8 tables with primary and foreign keys |
| `sql/02_load_data.sql` | Loads the CSV files and checks row counts |
| `sql/03_analysis.sql` | The 8 business questions, answered with SQL |
| `results/` | The output of each query as a CSV file |
| `make_charts.py` | Draws the charts below from the query results |
| `data/` | The CSV files |

## How to Run
```
createdb -U postgres olist
psql -U postgres -d olist -f sql/01_create_tables.sql
psql -U postgres -d olist -f sql/02_load_data.sql
psql -U postgres -d olist -f sql/03_analysis.sql
```
Run these from the project folder so the `data/` paths work.

## Data Preparation
- The original reviews file contains long Portuguese comments with line breaks, which split some rows. I kept only the review ID, order ID, score and date, and removed 60 broken rows (99,940 reviews remain).
- All analysis uses **delivered orders only**, so cancelled and unavailable orders do not inflate revenue.

## Key Findings
1. **96,478 delivered orders from 93,358 customers brought in about R$15.4 million**, with an average order value of R$159.88 (product price + freight).
2. **Orders grew fast in 2017**, from 750 in January to a peak of **7,289 in November 2017** (likely Black Friday), then levelled off at about 6,000–7,000 orders a month in 2018.
3. **Health & beauty is the top category by revenue (R$1.23 million)**, followed by watches & gifts and bed, bath & table.
4. **Orders take 12.6 days on average to arrive, and 8.1% arrive after the estimated date.**
5. **Late deliveries destroy satisfaction:** late orders get an average review of **2.55 out of 5**, compared with **4.28** for on-time orders. 54.6% of late orders get a 1- or 2-star review, compared with 9.5% of on-time orders.
6. **São Paulo (SP) is the biggest market** with 40,494 orders and the fastest delivery (8.8 days). Customers in states further away, such as Bahia (BA), wait more than twice as long (19.3 days).
7. **Only 3.0% of customers placed a second order.**
8. **Credit card is the main payment method**, covering 78.3% of payment value, followed by boleto (bank slip) at 17.9%.

![Monthly orders](images/monthly_orders.png)
![Review score late vs on time](images/reviews_late_vs_on_time.png)
![Top categories](images/top_categories.png)

## Recommendations
- Make on-time delivery a top priority: it has the clearest link to review scores in this data.
- Give more realistic delivery estimates for distant states, or add sellers and warehouses closer to them.
- Build a retention plan (follow-up emails, discounts on a second order), since almost all customers buy only once.
- Plan stock and delivery capacity for November, the busiest month.

## Limitations
- The data covers one marketplace in Brazil between 2016 and 2018.
- Late delivery and low reviews are linked in this data, but other factors (such as product quality) can also affect reviews.
