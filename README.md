# Berka Banking Data Analytics

I used Python, MySQL, and Power BI to turn the Berka dataset into a two-page banking dashboard. It helps a bank review loan risk, account activity, cash flow, and data quality in one place.

## Key Findings

1. **Regional defaults:** The highest default rate was `[FILL: region and rate]`, compared with `[FILL: region and rate]` for the lowest. This helps focus regional credit reviews.
2. **Overdraft history and loan health:** `[FILL: figure comparing loan health for accounts with and without overdraft history]`. This can help teams examine how account behavior relates to loan outcomes.
3. **Monthly cash flow:** `[FILL: amount, month, and trend]`. This gives analysts a view of when net transaction flows rise or fall.
4. **Loan defaults:** `[FILL: default rate and number of loans analyzed]`. This gives the bank a portfolio-level reference point for reviewing credit performance.

## Dashboard screenshots

![Executive Overview](dashboard/overview.png)

![Data Quality](dashboard/quality.png)

## Recommendations

- Review lending and repayment patterns in the region with the highest default rate.
- Compare loan outcomes across accounts with and without overdraft history before adjusting credit policies.
- Track months with falling net cash flow and investigate the transaction categories behind the change.

## How I built it

I loaded the Berka CSV files with a Python script, used MySQL to profile and clean the data, then built reporting views for Power BI. One problem I worked through was `[FILL: the issue you hit and how you fixed it]`.

**Tools:** Python · MySQL · Power BI · Berka dataset

## Data quality summary

I processed 1,079,680 rows across 8 source tables.  
I kept raw and cleaned tables separate; see [`docs/`](docs/) for checks and transformation details.

## Run it yourself

1. Clone this repository and install the loader dependency: `python -m pip install mysql-connector-python`.
2. Download the Berka dataset from [Kaggle](https://www.kaggle.com/datasets/marceloventura/the-berka-dataset), then put its 8 CSV files in `data/raw/`.
3. Run `python scripts/load_raw.py` and enter your local MySQL password when prompted.
4. In MySQL Workbench, run the scripts in `sql/` in filename order, from `01_create_raw_schema.sql` through `06_analytics_views.sql`.
5. Open `dashboard/banking_kpi_dashboard.pbix` in Power BI Desktop.

## KPI definitions

- **Default rate:** Finished-defaulted loans divided by all loans.
- **Overdraft share:** Distinct accounts with overdraft history divided by all distinct accounts.
- **Average account balance:** Average latest balance in the customer view.
- **Monthly net cash flow:** Mapped credits minus withdrawals, grouped by month.

Project report: [`dashboard/banking_data_analytics_project_report.pdf`](dashboard/banking_data_analytics_project_report.pdf).
