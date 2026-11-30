USE berka_bank_clean;

-- Phase 5 reporting views. CREATE OR REPLACE makes this script rerunnable.

CREATE OR REPLACE VIEW berka_bank_clean.vw_customer_360 AS
WITH transaction_summary AS (
    SELECT account_id,
           COUNT(*) AS transaction_count,
           MIN(balance) AS lowest_balance
    FROM berka_bank_clean.trans
    GROUP BY account_id
),
latest_transactions AS (
    SELECT account_id, balance,
           ROW_NUMBER() OVER (
               PARTITION BY account_id
               ORDER BY trans_date DESC, trans_id DESC
           ) AS row_rank
    FROM berka_bank_clean.trans
)
SELECT
    c.client_id,
    c.gender,
    c.birth_date,
    c.age_as_of_1999,
    c.district_id AS customer_district_id,
    customer_district.district_name AS customer_district_name,
    customer_district.region AS customer_region,
    a.account_id,
    a.account_date,
    a.frequency,
    TIMESTAMPDIFF(YEAR, a.account_date, '1999-12-31') AS account_age_years_as_of_1999,
    a.district_id AS account_district_id,
    account_district.district_name AS account_district_name,
    account_district.region AS account_region,
    COALESCE(ts.transaction_count, 0) AS transaction_count,
    lt.balance AS latest_balance,
    ts.lowest_balance,
    CASE WHEN COALESCE(ts.lowest_balance, 0) < 0 THEN 1 ELSE 0 END AS overdraft_flag
FROM berka_bank_clean.disp owner_disp
JOIN berka_bank_clean.client c
  ON c.client_id = owner_disp.client_id
JOIN berka_bank_clean.account a
  ON a.account_id = owner_disp.account_id
LEFT JOIN berka_bank_clean.district customer_district
  ON customer_district.district_id = c.district_id
LEFT JOIN berka_bank_clean.district account_district
  ON account_district.district_id = a.district_id
LEFT JOIN transaction_summary ts
  ON ts.account_id = a.account_id
LEFT JOIN latest_transactions lt
  ON lt.account_id = a.account_id AND lt.row_rank = 1
WHERE owner_disp.type = 'OWNER';

CREATE OR REPLACE VIEW berka_bank_clean.vw_loan_performance AS
WITH overdraft_summary AS (
    SELECT account_id,
           MIN(balance) AS lowest_balance,
           MAX(CASE WHEN balance < 0 THEN 1 ELSE 0 END) AS overdraft_history
    FROM berka_bank_clean.trans
    GROUP BY account_id
)
SELECT
    l.loan_id,
    l.account_id,
    l.loan_date,
    l.amount AS loan_amount,
    l.duration,
    l.payments,
    l.status,
    l.loan_health,
    a.account_date,
    TIMESTAMPDIFF(YEAR, a.account_date, l.loan_date) AS account_age_years_at_loan,
    TIMESTAMPDIFF(YEAR, a.account_date, '1999-12-31') AS account_age_years_as_of_1999,
    c.client_id AS owner_client_id,
    c.gender AS owner_gender,
    c.birth_date AS owner_birth_date,
    c.age_as_of_1999 AS owner_age_as_of_1999,
    a.district_id,
    d.district_name,
    d.region,
    d.inhabitants AS district_inhabitants,
    d.avg_salary AS district_avg_salary,
    d.unemployment_rate_95,
    d.unemployment_rate_96,
    COALESCE(os.overdraft_history, 0) AS overdraft_history,
    os.lowest_balance
FROM berka_bank_clean.loan l
JOIN berka_bank_clean.account a
  ON a.account_id = l.account_id
LEFT JOIN berka_bank_clean.disp owner_disp
  ON owner_disp.account_id = a.account_id AND owner_disp.type = 'OWNER'
LEFT JOIN berka_bank_clean.client c
  ON c.client_id = owner_disp.client_id
LEFT JOIN berka_bank_clean.district d
  ON d.district_id = a.district_id
LEFT JOIN overdraft_summary os
  ON os.account_id = a.account_id;

CREATE OR REPLACE VIEW berka_bank_clean.vw_monthly_transactions AS
SELECT
    CAST(DATE_FORMAT(t.trans_date, '%Y-%m-01') AS DATE) AS month_start,
    a.district_id,
    d.region,
    COUNT(*) AS transaction_count,
    SUM(t.amount) AS total_transaction_volume,
    SUM(
        CASE t.transaction_type
            WHEN 'Credit' THEN COALESCE(t.amount, 0)
            WHEN 'Withdrawal' THEN -COALESCE(t.amount, 0)
            WHEN 'Cash Withdrawal' THEN -COALESCE(t.amount, 0)
            ELSE 0
        END
    ) AS net_cash_flow
FROM berka_bank_clean.trans t
LEFT JOIN berka_bank_clean.account a
  ON a.account_id = t.account_id
LEFT JOIN berka_bank_clean.district d
  ON d.district_id = a.district_id
GROUP BY CAST(DATE_FORMAT(t.trans_date, '%Y-%m-01') AS DATE),
         a.district_id, d.region;

CREATE OR REPLACE VIEW berka_bank_clean.vw_data_quality_summary AS
SELECT
    'district.A12 question mark -> NULL' AS issue_name,
    (SELECT COUNT(*) FROM berka_bank_raw.district WHERE TRIM(A12) = '?') AS raw_issue_rows,
    (SELECT COUNT(*) FROM berka_bank_clean.district WHERE unemployment_rate_95 IS NULL) AS clean_resolved_rows,
    (SELECT COUNT(*) FROM berka_bank_clean.district WHERE unemployment_rate_95 IS NOT NULL AND CAST(unemployment_rate_95 AS CHAR) = '?') AS remaining_issue_rows
UNION ALL
SELECT
    'district.A15 question mark -> NULL',
    (SELECT COUNT(*) FROM berka_bank_raw.district WHERE TRIM(A15) = '?'),
    (SELECT COUNT(*) FROM berka_bank_clean.district WHERE crimes_95 IS NULL),
    (SELECT COUNT(*) FROM berka_bank_clean.district WHERE crimes_95 IS NOT NULL AND CAST(crimes_95 AS CHAR) = '?')
UNION ALL
SELECT
    'order.k_symbol blank -> NULL',
    (SELECT COUNT(*) FROM berka_bank_raw.`order` WHERE TRIM(k_symbol) = ''),
    (SELECT COUNT(*) FROM berka_bank_clean.`order` WHERE k_symbol IS NULL),
    (SELECT COUNT(*) FROM berka_bank_clean.`order` WHERE TRIM(k_symbol) = '')
UNION ALL
SELECT
    'trans.operation blank -> NULL',
    (SELECT COUNT(*) FROM berka_bank_raw.trans WHERE TRIM(operation) = ''),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE operation IS NULL),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE TRIM(operation) = '')
UNION ALL
SELECT
    'trans.k_symbol blank -> NULL',
    (SELECT COUNT(*) FROM berka_bank_raw.trans WHERE TRIM(k_symbol) = ''),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE k_symbol IS NULL),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE TRIM(k_symbol) = '')
UNION ALL
SELECT
    'trans.bank blank -> NULL',
    (SELECT COUNT(*) FROM berka_bank_raw.trans WHERE TRIM(bank) = ''),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE bank IS NULL),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE TRIM(bank) = '')
UNION ALL
SELECT
    'trans.account blank -> NULL',
    (SELECT COUNT(*) FROM berka_bank_raw.trans WHERE TRIM(account) = ''),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE account IS NULL),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE TRIM(account) = '')
UNION ALL
SELECT
    'account.frequency Czech codes translated',
    (SELECT COUNT(*) FROM berka_bank_raw.account WHERE TRIM(frequency) IN ('POPLATEK MESICNE','POPLATEK TYDNE','POPLATEK PO OBRATU')),
    (SELECT COUNT(*) FROM berka_bank_clean.account WHERE frequency IN ('Monthly Issuance','Weekly Issuance','Issuance After Transaction')),
    (SELECT COUNT(*) FROM berka_bank_clean.account WHERE frequency IN ('POPLATEK MESICNE','POPLATEK TYDNE','POPLATEK PO OBRATU'))
UNION ALL
SELECT
    'trans.type Czech codes translated',
    (SELECT COUNT(*) FROM berka_bank_raw.trans WHERE TRIM(type) IN ('PRIJEM','VYDAJ','VYBER')),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE transaction_type IN ('Credit','Withdrawal','Cash Withdrawal')),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE transaction_type IN ('PRIJEM','VYDAJ','VYBER'))
UNION ALL
SELECT
    'trans.operation Czech codes translated',
    (SELECT COUNT(*) FROM berka_bank_raw.trans WHERE TRIM(operation) IN ('VYBER KARTOU','VKLAD','PREVOD Z UCTU','VYBER','PREVOD NA UCET')),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE operation IN ('Credit Card Withdrawal','Credit in Cash','Collection from Another Bank','Withdrawal in Cash','Remittance to Another Bank')),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE operation IN ('VYBER KARTOU','VKLAD','PREVOD Z UCTU','VYBER','PREVOD NA UCET'))
UNION ALL
SELECT
    'order.k_symbol Czech codes translated',
    (SELECT COUNT(*) FROM berka_bank_raw.`order` WHERE TRIM(k_symbol) IN ('POJISTNE','SIPO','LEASING','UVER')),
    (SELECT COUNT(*) FROM berka_bank_clean.`order` WHERE k_symbol IN ('Insurance Payment','Household Payment','Leasing','Loan Payment')),
    (SELECT COUNT(*) FROM berka_bank_clean.`order` WHERE BINARY k_symbol IN (BINARY 'POJISTNE', BINARY 'SIPO', BINARY 'LEASING', BINARY 'UVER'))
UNION ALL
SELECT
    'trans.k_symbol Czech codes translated',
    (SELECT COUNT(*) FROM berka_bank_raw.trans WHERE TRIM(k_symbol) IN ('POJISTNE','SLUZBY','UROK','SANKC. UROK','SIPO','DUCHOD','UVER')),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE k_symbol IN ('Insurance Payment','Statement Payment','Interest Credited','Sanction Interest','Household','Old-Age Pension','Loan Payment')),
    (SELECT COUNT(*) FROM berka_bank_clean.trans WHERE k_symbol IN ('POJISTNE','SLUZBY','UROK','SANKC. UROK','SIPO','DUCHOD','UVER'));

-- Confirm that all eight raw/clean table row counts still match.
CREATE OR REPLACE VIEW berka_bank_clean.vw_row_count_reconciliation AS
SELECT 'account' AS table_name, (SELECT COUNT(*) FROM berka_bank_raw.account) AS raw_rows, (SELECT COUNT(*) FROM berka_bank_clean.account) AS clean_rows
UNION ALL SELECT 'card', (SELECT COUNT(*) FROM berka_bank_raw.card), (SELECT COUNT(*) FROM berka_bank_clean.card)
UNION ALL SELECT 'client', (SELECT COUNT(*) FROM berka_bank_raw.client), (SELECT COUNT(*) FROM berka_bank_clean.client)
UNION ALL SELECT 'disp', (SELECT COUNT(*) FROM berka_bank_raw.disp), (SELECT COUNT(*) FROM berka_bank_clean.disp)
UNION ALL SELECT 'district', (SELECT COUNT(*) FROM berka_bank_raw.district), (SELECT COUNT(*) FROM berka_bank_clean.district)
UNION ALL SELECT 'loan', (SELECT COUNT(*) FROM berka_bank_raw.loan), (SELECT COUNT(*) FROM berka_bank_clean.loan)
UNION ALL SELECT 'order', (SELECT COUNT(*) FROM berka_bank_raw.`order`), (SELECT COUNT(*) FROM berka_bank_clean.`order`)
UNION ALL SELECT 'trans', (SELECT COUNT(*) FROM berka_bank_raw.trans), (SELECT COUNT(*) FROM berka_bank_clean.trans);

