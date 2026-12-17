# Superstore Sales Analysis: Where Does the Business Lose Money? (MySQL)

**Business question:** a US retailer grew sales ~51% from 2015 to 2018 but keeps only ~12.5 cents of profit per dollar of sales. Which products, regions and discount levels are costing it money, and what should it change?

**Tools:** MySQL 8 (CTEs, window functions, joins, subqueries, CASE) · **Data:** Sample Superstore, a public retail dataset, 9,994 order lines, Jan 2015 – Dec 2018

## Headline results

| Metric | Value |
|---|---|
| Total sales | $2,297,200.86 |
| Total profit | $286,397.02 (12.47% margin) |
| Orders / customers | 5,009 / 793 |
| Sales growth | 2016: -2.8%, 2017: +29.5%, 2018: +20.4% |

## Key findings and recommendations

1. **Heavy discounting is the biggest profit leak.** Lines with no discount earn a 29.5% margin and 1-20% discounts earn 11.9%, but 21-40% discounts run at -15.3% and 40%+ at -77.4%. Lines discounted 20% or less earned $421,773 in profit, while the 1,393 lines discounted above 20% lost $135,376. *(Q6)*
   **Recommendation:** cap discounts at 20% unless a manager approves.
2. **72% of all loss-making lines carry a discount of 30% or more**, and those lines account for about 89% of the dollars lost ($138.5K of $156.1K). *(Q14)*
3. **Tables, Bookcases and Supplies are the only loss-making sub-categories.** Tables lose $17,725 overall (-8.6% margin). But Tables lines with a discount under 30% earn $12,973, while the 176 lines at 30%+ lose $30,698, so the loss comes from discounting, not the product. Bookcases show the same pattern. *(Q5 and a follow-up check)*
   **Recommendation:** stop deep discounts on Tables and Bookcases before dropping them.
4. **Central is the weakest region** (7.9% margin vs 14.9% in West), and it discounts the most: average discount 24% vs 11% in West. Its Furniture margin is -1.75%. *(Q7)*
   **Recommendation:** review Central's discount approvals first.
5. **The top customer by sales loses money.** Sean Miller is #1 with $25,043 in sales but -$1,981 in profit. *(Q4)*
   **Recommendation:** rank customers by profit, not only by sales.
6. **A quarter of customers drive over half of sales.** The 199 Platinum customers generate 55% of sales. 99 customers (12.5%) have not ordered in the last 12 months of data. *(Q11, Q15)*
   **Recommendation:** run a win-back campaign for the inactive group, starting with high spenders.
7. **Sales are seasonal.** September and November-December peak every year, and January-February are the weakest months (Nov 2018 reached $118K; Feb 2015 was $4.5K). *(Q2)*
   **Recommendation:** plan stock and staffing around Q4.
8. **Shipping:** Standard Class averages 5.0 days, Second Class 3.2, First Class 2.2 and Same Day under 0.1. *(Q10)*

*Note:* the 98.5% repeat-customer rate (Q9) is high because the dataset has only 793 customers over four years, so it is not a strong signal on its own.

## Data model

```
customers (customer_id PK, customer_name, segment)
    1 --- *
orders (order_id PK, order_date, ship_date, ship_mode, customer_id FK, city, state, region)
    1 --- *
order_lines (row_id PK, order_id FK, product_id, product_name, category, sub_category,
             sales, quantity, discount, profit)
```
The flat CSV is loaded into `superstore_raw`, then split into these three tables.

## Data quality checks

- 9,994 rows, no duplicate row IDs, no nulls in sales, profit, dates or order IDs
- No order shipped before it was placed
- 11 lines are missing a postal code (not used in the analysis)

## Questions answered

| # | Question | SQL concepts |
|---|---|---|
| Q1 | Overall KPIs | aggregates |
| Q2 | Monthly sales and MoM growth | CTE, `LAG` |
| Q3 | Yearly sales, profit and YoY growth | CTE, `LAG` |
| Q4 | Top 10 customers by sales | 3-table join, `RANK` |
| Q5 | Which sub-categories lose money | `GROUP BY`, `HAVING` |
| Q6 | Discount level vs margin | `CASE` buckets |
| Q7 | Region performance and share of sales | window `SUM() OVER ()` |
| Q8 | Top 3 products by profit per category | CTE, `ROW_NUMBER`, `PARTITION BY` |
| Q9 | Repeat customer rate | CTE, conditional sum |
| Q10 | Delivery time by ship mode | `DATEDIFF` |
| Q11 | Customer tiers by spend | CTE, `NTILE` |
| Q12 | Yearly sales by category | multi-column `GROUP BY` |
| Q13 | Ten biggest loss-making products | `ORDER BY`, `LIMIT` |
| Q14 | Are loss-making lines the heavily discounted ones | `CASE`, filtering |
| Q15 | Customers inactive for 12+ months | CTEs, `CROSS JOIN`, date math |

## How to run

1. Open `sql/superstore_analysis.sql` in MySQL 8 (Workbench, DBeaver, TablePlus, etc.).
2. Run Step 0 to create the database and `superstore_raw`.
3. Import `data/superstore.csv` into `superstore_raw` (first row is a header; columns are already in order and dates are `yyyy-mm-dd`), or use the `LOAD DATA` command in the file.
4. Run the rest of the file. `results/` has the output of each query as CSV.

## Repository layout

```
data/superstore.csv        cleaned dataset (9,994 rows)
sql/superstore_analysis.sql  schema, data model, quality checks, 15 queries
results/q1.csv ... q15.csv  query outputs
```

## Author

YOUR NAME · your.email@example.com · LinkedIn / GitHub link
