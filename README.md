# Berka Banking Data Analytics

I used Python, MySQL, and Power BI to turn the Berka dataset into views of loan risk, account activity, cash flow, and data quality. These views can help a bank spot patterns worth investigating before making lending or account-service decisions.

## Key Findings

1. **Default rates by region:** `[FILL: highest region and rate; lowest region and rate]`. This helps credit teams decide where to review lending patterns.
2. **Overdraft history and loan health:** `[FILL: loan-health rates for accounts with and without overdraft history]`. This can show whether overdraft history is associated with different loan outcomes.
3. **Monthly cash flow:** `[FILL: peak month and value; lowest month and value or overall trend]`. This helps analysts identify periods that may need a closer look.
4. **Portfolio default rate:** `[FILL: defaulted loan count, total loan count, and rate]`. This gives the regional and account-level findings a portfolio context.

## Dashboard screenshots

![Executive Overview](dashboard/overview.png)

![Data Quality](dashboard/quality.png)

## Recommendations

- Review lending and repayment patterns in the region with the highest default rate.
- Compare loan outcomes for accounts with and without overdraft history before changing credit rules.
- Investigate transaction categories during months with the largest cash-flow drops.

## How I built it

I used Python to load and check the CSV files, MySQL to profile and clean the tables, and Power BI to report loan, account, transaction, and quality measures. One problem I worked through was `[FILL: problem you faced and how you solved it]`.

**Tools:** Python · MySQL · Power BI · Berka dataset

## Data quality summary

I processed 1,079,680 rows across 8 source tables and kept raw and cleaned data in separate schemas.
See [`docs/`](docs/) for validation and transformation details.

## Run it yourself

1. Clone the repo and install `mysql-connector-python` with `python -m pip install mysql-connector-python`.
2. Download the Berka CSV files from [Kaggle](https://www.kaggle.com/datasets/marceloventura/the-berka-dataset) and place them in `data/raw/`.
3. Run `python scripts/load_raw.py`, then enter your local MySQL password when prompted.
4. In MySQL Workbench, run the scripts in `sql/` in filename order.
5. Open `dashboard/banking_kpi_dashboard.pbix` in Power BI Desktop.

## KPI definitions

- **Default rate:** Finished-defaulted loans divided by all loans.
- **Overdraft share:** Accounts with overdraft history divided by distinct accounts.
- **Average balance:** Mean latest balance in the customer view.
- **Monthly net cash flow:** Mapped credits minus withdrawals, grouped by month.
