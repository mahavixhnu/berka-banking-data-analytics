# Berka Banking Data Analytics Project Report

**Report date:** 30 November 2026  
**Project status:** Core analysis, Power BI dashboard, and HR-ready PDF report complete.

## Executive summary

This project builds a reproducible MySQL workflow for loading, auditing, cleaning, validating, and analyzing the Berka banking dataset, then presents the results in Power BI. The raw source is retained separately from typed clean tables. All eight clean tables preserve the source row counts, all 28 validation checks returned zero failures, and all eight audited account, client, district, and transaction relationships had zero orphan rows.

The Power BI file contains two pages: **Executive Banking Overview** and **Data Quality Audit**. The overview includes five KPI cards, default rate by region, monthly net cash flow, and an overdraft-history breakdown by loan health.

## Project objectives

- Load the eight source CSV files into a MySQL raw schema and reconcile ingestion counts.
- Profile keys, null/blank values, dates, birth-number encodings, category values, and foreign-key candidates before cleaning.
- Build typed clean tables while retaining every source row and documenting transformations.
- Add relational constraints and verify data quality with repeatable SQL checks.
- Create reporting views and a Power BI report for banking and data-quality analysis.

## Tools and deliverables

| Area | Tool or artifact |
|---|---|
| Relational database | MySQL 8 (`berka_bank_raw`, `berka_bank_clean`) |
| Raw CSV ingestion | Python 3.12 and `mysql-connector-python` (`scripts/load_raw.py`) |
| SQL development | MySQL Workbench |
| Dashboard | Power BI Desktop |
| Source data | Eight Berka CSV files under `data/raw` |
| Dashboard file | `dashboard/banking_kpi_dashboard.pbix` |
| HR-ready report with dashboard pages | `dashboard/banking_data_analytics_project_report.pdf` |
| Audit evidence | `docs/audit_baseline.md` |

## Dataset and ingestion

The dataset contains account, card, client, disposition, district, loan, order, and transaction records. Phase 1 loaded the CSVs into `berka_bank_raw`. The Python ingestion script validated delimiters, encodings, source row counts, and database row counts.

| Raw table | Rows |
|---|---:|
| account | 4,500 |
| card | 892 |
| client | 5,369 |
| disp | 5,369 |
| district | 77 |
| loan | 682 |
| order | 6,471 |
| trans | 1,056,320 |
| **Total** | **1,079,680** |

All eight database counts matched the corresponding CSV source counts.

## Audit findings

The baseline audit found no missing or duplicate candidate primary keys in the eight tables. It also found no malformed dates in `account.date`, `card.issued`, `loan.date`, or `trans.date`.

All 5,369 client birth-number values were six digits and had valid encoded month values. The source uses months 51–62 as an encoded form of January–December; the clean transformation subtracts 50 for those values. Birth dates and ages are interpreted using the dataset's two-digit year as 19YY, with `age_as_of_1999` calculated as of 31 December 1999.

The audit found no orphan rows in the eight checked relationships:

- account → district
- client → district
- disposition → account and client
- card → disposition
- loan → account
- order → account
- transaction → account

The audit also surfaced missing or blank source values that are preserved as documented nulls in the clean layer. Notable raw counts include 1,379 blank order symbols; 183,114 blank transaction operations; 535,314 blank transaction symbols; 782,812 blank transaction bank values; and 760,931 blank transaction counterparty account values. These are treated as source-data characteristics, not automatically as failed rows.

## Cleaning and modeling

Phase 3 created typed clean tables in `berka_bank_clean`. Numeric identifiers and measures were converted to appropriate integer or decimal types, date strings were parsed as dates, and empty strings, whitespace-only values, and source `?` markers were normalized to `NULL` where applicable. The raw schema remains available for comparison.

Selected Czech labels were translated into readable English labels for account frequency, loan status, transaction type, transaction operation, and payment symbols. Loan statuses map as follows:

| Source code | Clean status | Loan health |
|---|---|---|
| A | Finished Paid | Good |
| B | Finished Defaulted | Bad |
| C | Running OK | Good |
| D | Running In Debt | Bad |

No source records were intentionally dropped. The clean row count matched the raw row count for every table.

Phase 4 added primary keys, foreign keys, and indexes to the clean layer. The validation script contains 28 checks covering null and duplicate primary keys, orphan foreign keys, negative loan amounts, invalid genders, future birth dates, and loans dated before account creation. **All 28 checks returned `failed_rows = 0`.**

## Analytics views

The SQL reporting layer in `sql/06_analytics_views.sql` creates:

- `vw_customer_360`: owner-client, account, district, transaction-count, latest-balance, and overdraft-history fields.
- `vw_loan_performance`: loan status and amount, account/customer/district attributes, and account overdraft history.
- `vw_monthly_transactions`: transaction totals and monthly net cash flow by district and region.
- `vw_data_quality_summary`: raw issue counts, clean resolved counts, and remaining issue counts for 12 tracked cleaning/mapping checks.
- `vw_row_count_reconciliation`: raw-versus-clean record counts for all eight tables.

The quality summary showed zero remaining issues for the tracked null conversions and translations, including the corrected case-sensitive check for translated order payment symbols.

## Power BI dashboard

The saved report has two pages:

1. **Executive Banking Overview** — KPI cards for loan volume, default rate, distinct accounts, average latest balance, and overdraft-account share; a regional default-rate chart; a monthly net-cash-flow line chart; and a stacked loan-health/overdraft-history breakdown.
2. **Data Quality Audit** — a table using `issue_name`, `raw_issue_rows`, `clean_resolved_rows`, and `remaining_issue_rows` from `vw_data_quality_summary`.

The Power BI `Default Rate %` measure counts loans with status `Finished Defaulted` divided by all loans. This intentionally differs from counting `loan_health = "Bad"`, which also includes loans that are still running in debt. The latter is a broader bad-loan share, not a default-only rate.

The dashboard currently uses Power BI's automatic compact units on cards, so the distinct-account value is displayed as `5K` and monetary values use `K`/`M` abbreviations. The underlying measure values are not rounded by this display choice. The report's currency symbol is a Power BI formatting choice; confirm the desired currency label before presenting the figures as a specific currency.

## Results and interpretation

The dashboard currently reports a default rate of **4.55%** and an overdraft-account share of **6.40%**. It displays average latest account balance at approximately **43.81K** and total loan volume at approximately **103.26M** in the dataset's amount units. These amounts are historical dataset measures; they should not be presented as current banking performance or as a currency-specific valuation without additional context.

The regional chart compares default rates across the regions represented in the loan view. The monthly line chart shows the net of credits and the transaction types mapped as withdrawals. The loan-health chart compares `Good` and `Bad` loan groups against account overdraft history. These visuals are descriptive and do not establish causal relationships.

## Project status and remaining work

| Deliverable | Status |
|---|---|
| Raw ingestion and source-count reconciliation | Complete |
| Baseline data audit | Complete |
| Typed clean tables and transformations | Complete |
| Keys, constraints, indexes, and SQL validation | Complete; 28/28 checks passed |
| Reporting views | Complete |
| Two-page Power BI report saved as PBIX | Complete |
| Power BI dashboard pages embedded in HR-ready PDF | Complete |

The final PDF includes the project summary followed by the **Executive Banking Overview** and **Data Quality Audit** pages exported from Power BI.

## Reproduction guide

1. Run `scripts/load_raw.py` to load the source CSVs into `berka_bank_raw` and check source/database row-count agreement.
2. Execute the SQL scripts in order: `01_create_raw_schema.sql`, `02_data_audit.sql`, `03_clean_and_transform.sql`, `04_add_constraints_indexes.sql`, `05_quality_validation.sql`, and `06_analytics_views.sql`.
3. Confirm the clean-versus-raw counts and validation results using `docs/audit_baseline.md` and the reconciliation view.
4. Open `dashboard/banking_kpi_dashboard.pbix` in Power BI Desktop to review the report pages.

## Project files

- SQL scripts: `sql/`
- Ingestion script: `scripts/load_raw.py`
- Audit baseline and validation evidence: `docs/audit_baseline.md`
- Power BI report: `dashboard/banking_kpi_dashboard.pbix`
