# Berka Banking Data Analytics

I loaded the Berka banking CSVs into MySQL, cleaned the tables, and built Power BI views for loan risk, account activity, cash flow, and data quality.

## Key findings

1. **Portfolio view:** Power BI shows 31 finished defaults among 682 loans, or **4.55%**. Looking only at loans with a finished outcome, the notebook finds 31 defaults among 234 completed loans, or **13.2%**. Those figures use different denominators; the latter leaves out 448 loans still in progress.
2. **Regional variation:** Completed loans in West Bohemia had 5 defaults among 22 loans (**22.7%**). East Bohemia had none among 19. These groups are small, so they are leads for review rather than stable regional rankings.
3. **Loan amount:** The 150,000+ amount group had 14 defaults among 48 completed loans (**29.2%**); the 100,000 to 149,999 group had 1 among 31 (**3.2%**).
4. **Duration:** The 60-month group had 1 default among 4 completed loans (**25%**). For 12-month loans, it was 10 among 103 (**9.7%**). The 60-month result is based on very few loans.

![Executive Banking Overview dashboard page](dashboard/overview.png)

![Data Quality Audit dashboard page](dashboard/quality.png)

## Recommendations

- Review the West Bohemia and larger-loan groups with a broader, more recent sample before changing lending rules.
- Compare repayment history and borrower context for loans with similar amounts and terms.
- Track these measures over time, and treat small groups as prompts for investigation rather than automatic decisions.

## What I built

I used Python to load and check the CSVs, MySQL to profile and clean the tables, and Power BI to create a two-page dashboard. My first account import returned 4,499 rows instead of 4,500. I changed the loader to count parsed CSV records before import and check the database count afterward; the next load matched 4,500.

The SQL, Python loader, dashboard, report, and loan analysis notebook are in this repository. The notebook focuses on completed loans and includes charts by region, duration, and amount.

- [Open the Power BI report](dashboard/banking_kpi_dashboard.pbix)
- [Read the project report](dashboard/banking_data_analytics_project_report.pdf)
- [Open the loan default analysis notebook](notebooks/loan_default_drivers.ipynb)
- [See the short two-page dashboard preview](dashboard/dashboard_preview.gif)

For row-count checks and validation results, see [the validation notes](docs/audit_baseline.md).

## Run it yourself

1. Clone this repository and install the loader dependency with `python -m pip install mysql-connector-python`.
2. Download the Berka CSV files from [Kaggle](https://www.kaggle.com/datasets/marceloventura/the-berka-dataset) and extract them into `data/raw/`.
3. Run `python scripts/load_raw.py`. The script asks for your local MySQL password when it connects.
4. In MySQL Workbench, run the six SQL files in `sql/` in filename order.
5. Open `dashboard/banking_kpi_dashboard.pbix` in Power BI Desktop.

To run the loan notebook, install `requirements-notebook.txt` and open `notebooks/loan_default_drivers.ipynb` from the project root.

## Measures

- **Power BI default rate:** finished-defaulted loans divided by all loans in the dataset.
- **Notebook default rate:** finished-defaulted loans divided by loans with a completed status, A or B.
- **Overdraft share:** accounts with overdraft history divided by distinct accounts.
- **Monthly net cash flow:** mapped transaction credits minus withdrawals, grouped by month.
