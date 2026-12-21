# Data Analytics Portfolio

## Online Retail | Sales Performance

A Power BI report exploring transaction value, units sold, country distribution and monthly sales using the UCI Online Retail dataset.

![Online Retail sales dashboard](online-retail-dashboard.png)

### Data and method

The source contains 541,909 transaction rows from December 2010 to December 2011. The analysis keeps rows with positive quantity and unit price (530,104 rows), retaining invoice date, country, quantity and unit price.

Gross sales is quantity multiplied by unit price. The report sums gross sales and units, compares countries and plots gross sales by month. Returns and non-positive prices are excluded, so gross sales is not net revenue.

### What the snapshot shows

The filtered data totals approximately GBP 10.67 million in gross sales and 6 million units. The United Kingdom dominates the country comparison, and monthly sales rise sharply towards November 2011. December 2011 is a partial month and should not be compared as a full month.

### Reproduce

Download the source workbook from the dataset page below. In Power BI, import it, filter quantity and unit price to positive values, calculate gross sales as quantity times unit price, then aggregate by country and invoice month. This repository contains a static preview, not the interactive PBIX or raw workbook.

### Source and attribution

Chen, D. (2015). [Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail). UCI Machine Learning Repository. DOI: [10.24432/C5BW33](https://doi.org/10.24432/C5BW33). Dataset licence: CC BY 4.0.

## SQL: retail sales analysis

[View the SQLite script](sql-retail/retail_analysis.sql)

A self-contained analysis using a small synthetic retail dataset. It demonstrates monthly sales trends, repeat customer counts and product-level net sales using SQL aggregation and common table expressions. The sample is illustrative, not the UCI dataset used in the dashboard.

Run the script in SQLite to create the sample tables and execute the analysis queries. It was tested with Python's sqlite3 module.

From the script directory: `sqlite3 :memory: < retail_analysis.sql` (SQLite 3.25+). Refunds are assumed to be complete and in the order month; cancelled lines are excluded. Repeat customers have completed activity in an earlier month.

## Excel: retail KPI demo

[Download the workbook](retail-kpi-demo.xlsx)

A six-month synthetic sales dataset with formula-based profit, profit margin, month-over-month revenue change and a revenue trend chart. Open in Excel to explore or replace the sample inputs; this is illustrative data, not the UCI dataset.

## Python: retail sales summary

[View the Python script](retail_summary.py)

A standard-library example that validates synthetic or CSV transactions and summarizes positive sales revenue by month and product. Invalid rows, non-positive quantities or prices, and returns are skipped and counted. Revenue is gross, not net; the sample has no specified currency.

Run `python retail_summary.py` for the built-in sample, or `python retail_summary.py sales.csv` for a UTF-8 CSV with columns `date,product,quantity,unit_price`. Dates use YYYY-MM-DD; quantity is a whole number.

The built-in sample produces monthly revenue of 40, 70 and 60, product revenue of 90 for Mug and 80 for Bag, and one skipped row. These are illustrative values.
