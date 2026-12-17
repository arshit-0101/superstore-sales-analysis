# Superstore Sales Analysis: Where Does the Business Lose Money?

**A SQL-based business analytics project investigating sales performance, profitability, discounting strategies, customer behaviour and regional performance using MySQL 8.0.**

## Project Overview

A US-based retailer generated over **$2.29 million in sales** between 2015 and 2018, yet maintained an overall profit margin of just 12.47%.

The objective of this project is to investigate the factors affecting profitability and identify opportunities for improving business performance.

Using SQL, I analysed 9,994 transaction records to answer key business questions:

- Which products and categories generate losses?
- How do discounts affect profitability?
- Which regions perform best and worst?
- Who are the most valuable customers?
- What sales trends and seasonal patterns can be identified?
- How can customer inactivity and shipping performance be evaluated?

## Technology Stack

- **Database:** MySQL 8.0
- **Language:** SQL
- **Dataset:** Sample Superstore (public retail dataset)
- **Analysis techniques:** Joins, CTEs, subqueries, aggregations and window functions.

## Business Performance: At a Glance

| Metric | Result |
|---|---:|
| Total Sales | $2,297,200.86 |
| Total Profit | $286,397.02 |
| Profit Margin | 12.47% |
| Total Orders | 5,009 |
| Unique Customers | 793 |
| Transaction Records | 9,994 |
| Analysis Period | 2015–2018 |

## Key Business Findings & Recommendations

### 1. Heavy Discounting Is the Biggest Profitability Concern

- No discount: 29.5% profit margin.
- 1–20% discount: 11.9% profit margin.
- 21–40% discount: -15.3% profit margin.
- Above 40% discount: -77.4% profit margin.

The 1,393 transaction lines with discounts above 20% collectively generated a loss of approximately $135,376.

**Recommendation:** Introduce a 20% discount threshold, with higher discounts requiring managerial approval.

### 2. Deep Discounts Account for Most Loss-Making Transactions

Approximately 72% of loss-making transaction lines involved discounts of 30% or more. These accounted for approximately 89% of total losses.

**Recommendation:** Review high-discount transactions and introduce stricter discount approval policies.

### 3. Furniture Subcategories Require Attention

Tables, Bookcases and Supplies are the three loss-making subcategories.

Tables alone generated an overall loss of approximately $17,725.

Further analysis suggests that deep discounting is a major contributor to losses in Tables and Bookcases.

**Recommendation:** Review discounting strategies before discontinuing these products.

### 4. Central Region Has the Lowest Profitability

- Central profit margin: 7.9%.
- West profit margin: 14.9%.
- Average discount in Central: 24%.
- Average discount in West: 11%.

Central also records a negative Furniture profit margin of -1.75%.

**Recommendation:** Investigate regional pricing and discount policies, beginning with the Central region.

### 5. High Sales Do Not Always Mean High Profitability

The highest-ranked customer by sales, Sean Miller, generated approximately $25,043 in revenue but incurred a loss of approximately $1,981.

**Recommendation:** Evaluate customer profitability alongside revenue when designing customer retention and loyalty strategies.

### 6. A Small Customer Group Contributes Significantly to Revenue

The 199 Platinum customers account for approximately 55% of total sales.

Additionally, 99 customers have not placed an order in the final 12 months of the dataset.

**Recommendation:** Prioritise high-value inactive customers for targeted win-back campaigns.

### 7. Sales Show Clear Seasonal Patterns

September and November–December are consistently strong sales periods, while January–February tend to be weaker.

November 2018 recorded approximately $118K in sales.

**Recommendation:** Align inventory planning, marketing campaigns and staffing with seasonal demand.

### 8. Shipping Performance Varies by Shipping Mode

| Shipping Mode | Average Delivery Time |
|---|---:|
| Standard Class | 5.0 days |
| Second Class | 3.2 days |
| First Class | 2.2 days |
| Same Day | Under 0.1 days |

**Recommendation:** Use shipping performance metrics to evaluate delivery efficiency and customer service.

*Note: These findings describe historical associations in the dataset. They do not independently establish causation.*

## Database Design

The original flat dataset was organised into three analytical tables, alongside the raw staging table.

```text
customers
    |
    | 1
    |
    | *
orders
    |
    | 1
    |
    | *
order_lines
```

**Tables:**

- `superstore_raw`: Original imported dataset.
- `customers`: Customer identifiers, names and segments.
- `orders`: Order dates, shipping information and geographical details.
- `order_lines`: Product-level sales, quantities, discounts and profits.

Primary keys and indexes were created to support structured querying.

## SQL Concepts Demonstrated

This project covers 15 business questions using:

- Data aggregation: `SUM()`, `AVG()`, `COUNT()`
- Filtering and grouping: `WHERE`, `GROUP BY`, `HAVING`
- Joins: `INNER JOIN`
- Conditional logic: `CASE WHEN`
- Common Table Expressions (CTEs)
- Subqueries
- Window functions
- Ranking: `RANK()`, `ROW_NUMBER()`
- Analytical functions: `LAG()`, `NTILE()`
- Date functions: `YEAR()`, `DATE_FORMAT()`, `DATEDIFF()`

## Analysis Performed

| Query | Business Analysis |
|---|---|
| Q1 | Overall business KPIs |
| Q2 | Monthly sales and growth |
| Q3 | Yearly sales and profit trends |
| Q4 | Top 10 customers by sales |
| Q5 | Loss-making subcategories |
| Q6 | Discount impact on profitability |
| Q7 | Regional performance |
| Q8 | Top products by category |
| Q9 | Repeat customer analysis |
| Q10 | Delivery time by shipping mode |
| Q11 | Customer spending segmentation |
| Q12 | Yearly category performance |
| Q13 | Loss-making products |
| Q14 | Discount patterns in loss-making transactions |
| Q15 | Customer inactivity analysis |

## Data Quality Checks

The analysis includes checks for:

- Duplicate transaction identifiers.
- Missing values in important columns.
- Invalid order and shipping dates.
- Missing postal codes.

The dataset contains 9,994 records, with 11 records missing postal codes.

## Repository Structure

```text
superstore-sales-analysis/
│
├── data/
│   └── superstore.csv
│
├── sql/
│   └── superstore_analysis.sql
│
├── results/
│   ├── q1.csv
│   ├── q2.csv
│   ├── ...
│   └── q15.csv
│
└── README.md
```

## How to Run the Project

1. Install MySQL 8.0 or later.
2. Clone or download this repository.
3. Open `sql/superstore_analysis.sql` in MySQL Workbench.
4. Execute the initial database and raw table creation commands.
5. Import `data/superstore.csv` into `superstore_raw`.
6. Execute the remaining SQL script to create the analytical tables and run the business queries.
7. Explore the results in the `results/` directory.

## Future Improvements

- Develop an interactive Power BI dashboard.
- Implement RFM-based customer segmentation.
- Perform customer cohort and retention analysis.
- Expand geographical profitability analysis.
- Develop sales forecasting models.

## Author

**Arshit Goyal**

- GitHub: [github.com/arshit-0101/](https://github.com/arshit-0101)
- Email: arshitgoyal548@gmail.com

---

*This project demonstrates the application of SQL and business analytics techniques to identify profitability challenges and derive actionable business recommendations from retail transaction data.*
