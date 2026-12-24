# DMart Sales Analytics Project

## Project Overview

The DMart Sales Analytics Project aims to analyse sales performance, profitability, customer behaviour and product performance using Python, MS SQL Server and Power BI.

The project uses historical sales transaction data and prepares it for business intelligence and management reporting.

## Project Objectives

1. Analyse historical sales and profit performance.
2. Identify profitable and loss-making products.
3. Understand customer and regional sales performance.
4. Analyse discount impact on profitability.
5. Build a reusable data processing workflow.
6. Store processed data in MS SQL Server.
7. Develop interactive Power BI dashboards.
8. Generate actionable business insights.

## Technology Stack

- Python
- Pandas
- NumPy
- Jupyter Notebook
- OpenPyXL
- MS SQL Server
- Power BI
- Visual Studio Code

## Project Structure

```text
DMart_Sales_Analytics/
│
├── data/
│   ├── raw/
│   │   └── DMart Data Store.xlsx
│   │
│   └── processed/
│       └── DMart_Cleaned.xlsx
│
├── notebooks/
│   └── DMart_Sales_Analysis.ipynb
│
├── reports/
│
├── logs/
│
├── sql/
│
├── powerbi/
│
├── requirements.txt
├── .gitignore
└── README.md
```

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

## Project Phases

### Phase 1 – Business Requirement Analysis
- Review stakeholder requirements.
- Map business questions to dataset columns.
- Identify data limitations.
- Document analytical requirements.

### Phase 2 – Python Data Processing
- Import and inspect Excel data.
- Perform Exploratory Data Analysis.
- Analyse missing values and duplicates.
- Detect potential outliers.
- Clean and standardise data.
- Perform feature engineering.
- Export the cleaned Excel dataset.

### Phase 3 – MS SQL Server
- Create database and tables.
- Define appropriate data types.
- Load cleaned data.
- Validate data integrity.
- Write SQL queries for business questions.

### Phase 4 – SQL Business Analysis
- Perform sales and profit analysis.
- Analyse customers, products and regions.
- Evaluate discount impact.
- Generate business insights.

### Phase 5 – Power BI Dashboard
- Connect SQL Server to Power BI.
- Create data models.
- Develop DAX measures.
- Design interactive dashboards.
- Present management insights.

## Python Environment Setup

### 1. Create virtual environment

```bash
python -m venv venv
```

### 2. Activate environment (Windows PowerShell)

```powershell
.\venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Register Jupyter kernel

```bash
python -m ipykernel install --user --name dmart-env --display-name "Python (DMart Project)"
```

### 5. Run the notebook

Open:

`notebooks/DMart_Sales_Analysis.ipynb`

Select the Python (DMart Project) kernel and execute the notebook cells sequentially.

## Phase 2 Deliverables

- Cleaned Excel dataset.
- Missing value report.
- Descriptive statistics report.
- Outlier detection report.
- Categorical distribution reports.
- Processing history.
- Execution logs.

## Data Cleaning Rules

- Remove exact duplicate records.
- Preserve repeated Order IDs.
- Standardise text fields.
- Validate date and numeric data types.
- Validate business rules.
- Preserve negative profit records.
- Do not automatically remove outliers.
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

The Feedback? field is retained without assuming its business meaning.

## Project Status

- Phase 1: Business Requirement Analysis – Completed.
- Phase 2: Python Data Processing – Completed and verified.
- Phase 3: MS SQL Server – Pending.
- Phase 4: SQL Business Analysis – Pending.
- Phase 5: Power BI Dashboard – Pending.

## Author

DMart Sales Analytics Project

## Note

This project is developed for business analytics, data processing and management reporting purposes. Original source data should be preserved, and confidential business data should not be published in public repositories.