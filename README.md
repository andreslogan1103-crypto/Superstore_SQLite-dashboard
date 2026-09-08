# Superstore Sales Analysis

An end-to-end sales analysis project built with **SQLite and SQL**. It turns raw Superstore transaction data into business KPIs, customer insights, profitability analysis, and dashboard-ready reporting.

## Business objective

Answer the questions a sales manager would ask:

- How much revenue and profit did the business generate?
- Which regions, categories, and customer segments perform best?
- Is revenue changing over time?
- Do discounts reduce profitability?
- Which customers and products contribute the most value?

## Dataset

- Source: Superstore transactional sales data
- Database: `Superstore.db`
- Main table: `superstore_raw`
- Rows loaded: **19,988**

## Tools

- SQLite
- SQL
- Visual Studio Code with a SQLite extension
- Power BI or Tableau Public (recommended dashboard tool)

## Project files

| File | Purpose |
| --- | --- |
| `Superstore.db` | SQLite database containing the sales table |
| `Setup_Database.sql` | Detailed exploratory and business analysis queries |
| `dashboard_queries.sql` | Focused queries for dashboard KPIs and charts |
| `Superstore_raw` | Raw source data file |

## Dashboard design

Create six KPI cards:

1. Total Revenue
2. Total Profit
3. Profit Margin %
4. Total Orders
5. Total Customers
6. Average Order Value

Add these visuals:

| Visual | SQL section | Question answered |
| --- | --- | --- |
| Line chart: monthly revenue and profit | 2 | How is performance changing over time? |
| Bar chart: revenue and profit by category | 3 | Which category is strongest? |
| Bar chart: profit by region | 4 | Where is performance strongest? |
| Column chart: customer segments | 5 | Which customers create the most value? |
| Bar chart: profit margin by discount band | 6 | Are discounts hurting profit? |
| Top-10 bar chart: sub-categories | 7 | Which product groups drive revenue? |

## How to run the analysis

1. Open `Superstore.db` through the VS Code SQLite extension.
2. Open either `Setup_Database.sql` or `dashboard_queries.sql`.
3. Highlight one query, including its final semicolon.
4. Run **SQLite: Run Query** from the Command Palette.
5. Review the results and export a result set to CSV if you want to build the dashboard in Power BI or Tableau.

## Dashboard workflow

1. Run each block in `dashboard_queries.sql`.
2. Export each result table as a CSV file.
3. In Power BI or Tableau Public, import the exported CSV files.
4. Build the six KPI cards and six charts described above.
5. Save a dashboard screenshot in an `images` folder and add it to this README.

## Key findings

Complete this section after you build the dashboard. Use a number from your own query results in each statement.

- **Revenue:** The business generated $[amount] in total revenue.
- **Profitability:** Overall profit was $[amount], a [percentage]% profit margin.
- **Category insight:** [category] led revenue, while [category] generated the highest profit margin.
- **Regional insight:** [region] was the strongest region by [revenue/profit].
- **Discount insight:** [discount band] had the weakest profit margin, suggesting discount policy should be reviewed.

## Recommendations

- Reduce or review discounts in bands that produce weak or negative profit margins.
- Prioritize high-margin categories and sub-categories in sales campaigns.
- Replicate successful regional practices in lower-performing regions.
- Focus retention activity on high-value customer segments and top customers.

## Author

Camilo Andres Delgado Galvis · [LinkedIn](https://www.linkedin.com/in/camilo-andres-delgado-galvis-913b83300/) · [GitHub](https://github.com/andreslogan1103crypto)
