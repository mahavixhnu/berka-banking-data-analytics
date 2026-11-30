# Berka Banking Data Analytics

An end-to-end banking analytics portfolio project using **Python, MySQL, and Power BI**. It takes the Berka dataset from raw CSV files through data-quality checks and a clean relational model, then presents the results in an interactive two-page dashboard.

## Project summary

| | Result |
|---|---:|
| Source tables processed | 8 |
| Source records ingested | 1,079,680 |
| Raw and clean table counts reconciled | 8 of 8 |
| SQL data-quality checks passed | 28 of 28 |
| Orphan rows across audited relationships | 0 |

The project keeps the raw and cleaned data in separate MySQL schemas. This makes it possible to compare the source with the transformed tables and to review the cleaning decisions.

## What the dashboard shows

The Power BI report has two pages:

1. **Executive Banking Overview** — loan volume, default rate, account count, average latest balance, overdraft share, default rate by region, monthly net cash flow, and loan-health breakdown by overdraft history.
2. **Data Quality Audit** — source issue counts, clean-layer resolved counts, and remaining issue counts.

### View the deliverables

- [Open or download the Power BI report](dashboard/banking_kpi_dashboard.pbix)
- [Read the project report PDF, including both Power BI pages](dashboard/banking_data_analytics_project_report.pdf)
- [Read the detailed project report](docs/banking_data_analytics_project_report.md)
- [Review the audit baseline](docs/audit_baseline.md)

## How the data flows

```mermaid
flowchart LR
    A[Kaggle CSV files] --> B[Python ingestion and row-count checks]
    B --> C[(MySQL raw schema)]
    C --> D[SQL profiling and cleaning]
    D --> E[(MySQL clean schema)]
    E --> F[Keys, indexes, and 28 validation checks]
    E --> G[SQL analytics views]
    G --> H[Power BI dashboard]
```

## Dataset

This project uses [The Berka Dataset on Kaggle](https://www.kaggle.com/datasets/marceloventura/the-berka-dataset). The dataset archive and CSV files are intentionally not stored in this repository. Download them from Kaggle and extract the eight CSVs to `data/raw/` before running the loader.

| CSV file | Records |
|---|---:|
| `account.csv` | 4,500 |
| `card.csv` | 892 |
| `client.csv` | 5,369 |
| `disp.csv` | 5,369 |
| `district.csv` | 77 |
| `loan.csv` | 682 |
| `order.csv` | 6,471 |
| `trans.csv` | 1,056,320 |
| **Total** | **1,079,680** |

## Data preparation and validation

- Loaded source files into `berka_bank_raw`, checking file encoding, delimiter, source row count, and database row count.
- Created typed tables in `berka_bank_clean`; all eight clean-table counts match their raw-table counts.
- Converted identifier and measure fields to numeric types and parsed dates into date columns.
- Normalized empty and whitespace-only fields, plus source `?` markers where applicable, to SQL `NULL`.
- Translated selected Czech account-frequency, loan-status, transaction, operation, and payment-symbol labels.
- Added primary keys, foreign keys, and indexes. The eight audited relationships had zero orphan rows.
- Ran 28 SQL checks for keys, relationships, dates, loan values, gender codes, and birth dates; every check returned zero failures.

Missing source values are retained as documented nulls and summarized in the audit view; source rows are not silently discarded. The full audit evidence and transformation details are in [`docs/audit_baseline.md`](docs/audit_baseline.md) and the [project report](docs/banking_data_analytics_project_report.md).

## Repository layout

```text
sql/       Six ordered MySQL scripts for schema setup, audit, cleaning, validation, and views
scripts/   Python CSV-to-MySQL loader
docs/      Audit evidence and project report
dashboard/ Power BI PBIX and HR-ready PDF report
data/raw/  Local source CSVs (not tracked by Git)
```

## Run the project

### Requirements

- MySQL 8
- Python 3.12 or later
- MySQL Workbench
- Power BI Desktop to open the dashboard
- `mysql-connector-python` for the Python loader

### Steps

1. Clone this repository and open a terminal in its folder.
2. Install the Python dependency:

   ```powershell
   python -m pip install mysql-connector-python
   ```

3. Download the Berka dataset from Kaggle, extract the eight CSV files, and place them in `data/raw/`.
4. Run the ingestion script. It will prompt for the local MySQL `root` password; the password is not stored in the project files.

   ```powershell
   python scripts/load_raw.py
   ```

5. In MySQL Workbench, run each SQL file in the following order:

   ```text
   sql/01_create_raw_schema.sql
   sql/02_data_audit.sql
   sql/03_clean_and_transform.sql
   sql/04_add_constraints_indexes.sql
   sql/05_quality_validation.sql
   sql/06_analytics_views.sql
   ```

6. Open `dashboard/banking_kpi_dashboard.pbix` in Power BI Desktop to explore the report.

## KPI definitions and interpretation

- **Default rate** counts loans with status *Finished Defaulted* divided by all loans. The broader *Bad* loan-health grouping also includes loans still running in debt, so it represents a different population.
- **Overdraft account share** is the share of distinct customer accounts with an overdraft history in the dataset.
- **Monthly net cash flow** is calculated from the transaction categories mapped in the SQL reporting view.
- Amounts are historical dataset measures, not current banking performance. K/M abbreviations and currency symbols are display formatting; the source does not establish a verified currency valuation for these dashboard figures.

## Tools

`Python 3.12` · `MySQL 8` · `MySQL Workbench` · `Power BI Desktop`

