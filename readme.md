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
| Cleaned records | 8,045 |
| Final columns | 24 |
| Unique orders | 4,117 |
| Unique customers | 792 |

Historical date range: 01 January 2011 – 31 December 2014.

The cleaned dataset contains the original business columns and seven engineered analytical columns.

## Project Implementation

### Phase 1 – Business Requirement Analysis

- Reviewed the original business requirements.
- Examined the available sales dataset.
- Identified the analytical requirements.
- Documented data limitations and assumptions.

### Phase 2 – Python Data Processing

- Imported and inspected Excel data.
- Performed Exploratory Data Analysis.
- Analysed missing values and duplicate records.
- Identified potential outliers.
- Cleaned and standardised the dataset.
- Performed feature engineering.
- Exported the cleaned dataset.
- Generated supporting analytical reports.

### Phase 3 – MS SQL Server Implementation

- Created the DMartSalesDB database.
- Created the sales and load-control tables.
- Defined appropriate data types and relationships.
- Developed stored procedures for sales data insertion and retrieval.
- Implemented load tracking and validation.
- Loaded 8,045 cleaned records successfully into SQL Server.

### Phase 4 – SQL Business Analysis

- Analysed sales and profit performance.
- Examined customer and product performance.
- Evaluated regional sales and profitability.
- Analysed discount-related business performance.
- Developed SQL queries to support business analysis.

### Phase 5 – Power BI Dashboard

- Connected Power BI Desktop to SQL Server.
- Imported sales data using the retrieval stored procedure.
- Created a date table and data model.
- Developed DAX measures.
- Created KPI cards, slicers and interactive visualisations.
- Tested dashboard interactions and filtering behaviour.

### Phase 6 – Project Documentation and GitHub

- Prepared the final project report.
- Initialised local Git version control.
- Created a public GitHub repository.
- Uploaded the project notebook, SQL scripts and supporting configuration files.

## Python Environment Setup

### 1. Create a virtual environment

```bash
python -m venv venv
```

### 2. Activate the environment (Windows PowerShell)

```powershell
.\venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Register the Jupyter kernel

```bash
python -m ipykernel install --user --name dmart-env --display-name "Python (DMart Project)"
```

### 5. Run the notebook

Open:

`notebooks/DMart_Sales_Analysis.ipynb`

Select the appropriate Python environment and execute the notebook cells sequentially.

**Note:** The original Excel dataset is not included in this public repository. Provide the dataset locally before executing the notebook.

## SQL Server Implementation

**Database:** DMartSalesDB

The SQL scripts are organised as follows:

| File | Description |
|---|---|
| `01_create_database_and_tables.sql` | Database and table creation |
| `02_create_stored_procedures.sql` | Stored procedure creation |
| `03_verification_queries.sql` | Data and load verification |
| `04_sql_analysis.sql` | Business analysis queries |

The Python loading workflow uses SQL Server stored procedures to insert the cleaned sales records and track the data-loading process.

The retrieval procedure `dbo.sp_GetSalesData` provides sales data to Power BI.

## Power BI Dashboard

The dashboard includes the following reporting elements:

- Total Sales
- Total Profit
- Total Quantity
- Transactions
- Profit Margin
- Total Customers
- Date and Region slicers
- Sales, Profit and Quantity range slicers
- Geographical sales visualisation
- Sales by Sub-Category
- Quarterly Sales and Profit analysis
- Segment analysis
- Ship Mode analysis
- Regional sales analysis
- Top 5 Customers

The dashboard supports interactive filtering and cross-visual analysis.

## Daily Data Update Workflow

The intended data refresh process is:

1. Receive the latest sales Excel file in the agreed format.
2. Execute the Python data-processing and loading workflow.
3. Validate the data-loading status in SQL Server.
4. Refresh the Power BI report using the SQL Server retrieval procedure.
5. Review the updated dashboard.

Automated scheduled refresh through Power BI Service requires additional deployment and gateway configuration.

## Data Cleaning Rules

- Remove exact duplicate records.
- Preserve repeated Order IDs because they can represent multiple order lines.
- Standardise text fields.
- Validate date and numeric data types.
- Validate business rules.
- Preserve negative profit records.
- Do not automatically remove potential outliers.
- Do not invent missing business information.

## Feature Engineering

The following seven columns are generated:

1. Year
2. Month Number
3. Month Name
4. Quarter
5. Day of Week
6. Profit Margin %
7. Revenue per Unit

## Important Data Limitations

The original dataset does not contain:

- Ship Date
- Shipping Cost
- A confirmed Return Flag

The `Feedback?` field is retained without assuming its business meaning.

## Project Status

| Phase | Description | Status |
|---|---|---|
| Phase 1 | Business Requirement Analysis | Completed |
| Phase 2 | Python Data Processing | Completed |
| Phase 3 | MS SQL Server | Completed |
| Phase 4 | SQL Business Analysis | Completed |
| Phase 5 | Power BI Dashboard | Completed |
| Phase 6 | Documentation and GitHub | In progress |

## Data Confidentiality

The original business dataset and generated data extracts are not included in this public repository.

Database credentials and environment-specific configuration must be maintained locally. The actual `.env` file must never be committed to GitHub.

## Author

DMart Sales Analytics Project

## Note

This project demonstrates an end-to-end sales analytics workflow for business intelligence, data processing and management reporting. The implementation is based on the available dataset and the original business requirements.<<<<<<<