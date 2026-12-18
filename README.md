# E-Commerce Customer 360 & Revenue Intelligence

An end-to-end e-commerce analytics project using Python, PostgreSQL, SQL, and Power BI to analyze business performance, customer behavior, retention, and product revenue.

## Project Overview

This project uses the Olist Brazilian E-Commerce Public Dataset to build an end-to-end analytics solution.

The objective is to transform raw e-commerce data into actionable business insights through data cleaning, SQL analysis, customer segmentation, cohort analysis, and interactive Power BI dashboards.

## Business Objectives

- Analyze revenue and order performance over time.
- Identify high-value customers and customer segments.
- Understand customer purchasing frequency and spending behavior.
- Measure customer retention and repeat purchasing patterns.
- Identify top-performing product categories.
- Analyze geographical distribution of orders.

## Tools & Technologies

- **Python:** Pandas, NumPy, Matplotlib, Seaborn
- **Database:** PostgreSQL
- **SQL:** Business analysis, aggregations, CTEs, window functions, RFM analysis
- **Data Visualization:** Power BI
- **Development Environment:** VS Code, pgAdmin

## Project Workflow

1. Data collection and exploration
2. Data cleaning and preprocessing using Python
3. Loading cleaned datasets into PostgreSQL
4. SQL-based business analysis
5. Customer segmentation using RFM analysis
6. Customer cohort and retention analysis
7. Interactive Power BI dashboard development
8. Business insights and recommendations

## Key Business Metrics

| Metric | Result |
|---|---:|
| Total Revenue | R$13.22M |
| Delivered Orders | 96,478 |
| Unique Customers | 93,358 |
| Average Order Value | R$137.04 |

*Revenue represents delivered-order product revenue and excludes freight charges.*

## Customer Segmentation

Customers were segmented using Recency, Frequency, and Monetary (RFM) analysis.

The analysis identifies six customer segments:

- Champions
- Loyal Customers
- Potential Loyalists
- At Risk
- Lost Customers
- Needs Attention

The segmentation helps identify valuable customers and opportunities for targeted retention campaigns.

## Retention Analysis

Cohort analysis was performed using each customer's first delivered purchase month.

Key observation:
- Average month-one customer retention across the observed cohorts was approximately 5.45%.
- This indicates low repeat purchasing activity and highlights an opportunity to improve customer retention.

## Power BI Dashboard

The interactive dashboard contains four analytical pages:
### Dashboard Screenshots

#### 1. Executive Overview
![Executive Overview](reports/executive_overview.png)

#### 2. Customer 360
![Customer 360](reports/customer_360.png)

#### 3. Retention Analytics
![Retention Analytics](reports/retention_analytics.png)

#### 4. Product Intelligence
![Product Intelligence](reports/product_intelligence.png)

## Repository Structure

```text
ecommerce-customer-360-revenue-intelligence/
│
├── python/
│   ├── 01_eda_analysis.py
│   ├── 02_data_cleaning.py
│   ├── 03_load_data_to_postgres.py
│   └── test_connection.py
│
├── sql/
│   ├── 01_business_analysis.sql
│   └── 02_rfm_analysis.sql
│
├── powerbi/
│
├── reports/
│
├── .gitignore
└── README.md
```

## Skills Demonstrated

- Data cleaning and preprocessing
- Exploratory Data Analysis (EDA)
- SQL querying and business analysis
- PostgreSQL database management
- RFM customer segmentation
- Cohort retention analysis
- Data modeling and DAX measures
- Power BI dashboard development
- Translating analytical findings into business insights

## Future Improvements

- Add customer lifetime value analysis.
- Develop customer churn prediction.
- Automate data refresh and reporting.
- Expand customer-level revenue and profitability analysis.

## Author

**Anjali Thakur**

GitHub: https://github.com/Anjali-03-T