# DMart Sales Analytics – Development of a Dynamic and Interactive Sales Dashboard

## Project Overview

The DMart Sales Analytics project focuses on analysing historical sales performance, profitability, customer behaviour and product performance using Python, Microsoft SQL Server and Power BI.

The project implements an end-to-end data analytics workflow that processes Excel sales data, stores the cleaned data in SQL Server and presents business performance through an interactive Power BI dashboard.

The dashboard is designed around the business requirement for a reusable reporting solution that can accommodate daily sales data updates in a consistent Excel format.

## Project Objectives

1. Analyse historical sales and profit performance.
2. Identify profitable and loss-making products.
3. Understand customer and regional sales performance.
4. Analyse discount impact on profitability.
5. Build a reusable data processing workflow.
6. Store processed data in MS SQL Server.
7. Develop an interactive Power BI dashboard.
8. Support management reporting and business decision-making.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data processing and ETL |
| Pandas | Data cleaning and manipulation |
| NumPy | Numerical operations |
| Jupyter Notebook | Data analysis and exploration |
| OpenPyXL | Excel file processing |
| PyODBC | Python–SQL Server connectivity |
| MS SQL Server Express | Data storage and SQL analysis |
| Power BI Desktop | Interactive dashboard development |
| DAX | Dashboard calculations and measures |
| Visual Studio Code | Development environment |
| Git and GitHub | Version control and project hosting |

## Project Structure

The following structure represents the files currently maintained in the GitHub repository.

```text
DMart-Sales-Analytics/
│
├── notebooks/
│   └── DMart_Sales_Analysis.ipynb
│
├── sql/
│   ├── 01_create_database_and_tables.sql
│   ├── 02_create_stored_procedures.sql
│   ├── 03_verification_queries.sql
│   └── 04_sql_analysis.sql
│
├── .env.example
├── .gitignore
├── readme.md
└── requirements.txt
```

**Local project files:** The original and cleaned Excel datasets, generated CSV reports, execution logs, virtual environment and actual `.env` configuration are maintained locally and excluded from the public repository.

## Dataset Information

**Source:** DMart Data Store.xlsx  
**Worksheet:** Order Data

| Metric | Value |
|---|---:|
| Original records | 8,047 |
| Original columns | 17 |
| Exact duplicate rows | 2 |
| Cleaned records | 8,
