USE berka_bank_raw;

-- Phase 3: create typed clean tables and reload them from raw.
-- All source rows are retained. Unrecognized category values remain visible.
CREATE DATABASE IF NOT EXISTS berka_bank_clean
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS berka_bank_clean.district (
    district_id BIGINT,
    district_name VARCHAR(100),
    region VARCHAR(100),
    inhabitants BIGINT,
    munic_lt_499 INT,
    munic_500_1999 INT,
    munic_2000_9999 INT,
    munic_gt_10000 INT,
    cities_count INT,
    urban_ratio DECIMAL(8,2),
    avg_salary DECIMAL(12,2),
    unemployment_rate_95 DECIMAL(8,2),
    unemployment_rate_96 DECIMAL(8,2),
    entrepreneurs_per_1000 DECIMAL(8,2),
    crimes_95 BIGINT,
    crimes_96 BIGINT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS berka_bank_clean.account (
    account_id BIGINT,
    district_id BIGINT,
    frequency VARCHAR(80),
    account_date DATE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS berka_bank_clean.client (
    client_id BIGINT,
    birth_number VARCHAR(6),
    district_id BIGINT,
    birth_date DATE,
    gender VARCHAR(10),
    age_as_of_1999 SMALLINT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS berka_bank_clean.disp (
    disp_id BIGINT,
    client_id BIGINT,
    account_id BIGINT,
    type VARCHAR(20)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS berka_bank_clean.loan (
    loan_id BIGINT,
    account_id BIGINT,
    loan_date DATE,
    amount DECIMAL(12,2),
    duration SMALLINT,
    payments DECIMAL(12,2),
    status VARCHAR(40),
    loan_health VARCHAR(10)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS berka_bank_clean.card (
    card_id BIGINT,
    disp_id BIGINT,
    type VARCHAR(20),
    issued_date DATE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS berka_bank_clean.`order` (
    order_id BIGINT,
    account_id BIGINT,
    bank_to VARCHAR(10),
    account_to VARCHAR(30),
    amount DECIMAL(12,2),
    k_symbol VARCHAR(80)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS berka_bank_clean.trans (
    trans_id BIGINT,
    account_id BIGINT,
    trans_date DATE,
    transaction_type VARCHAR(30),
    operation VARCHAR(80),
    amount DECIMAL(12,2),
    balance DECIMAL(12,2),
    k_symbol VARCHAR(80),
    bank VARCHAR(10),
    account VARCHAR(30)
) ENGINE=InnoDB;

-- Child-first deletion also makes this safe to rerun after Phase 4 adds foreign keys.
-- Temporarily bypass Workbench safe-update checks for full-table reloads.
SET @phase3_previous_safe_updates = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;
START TRANSACTION;
DELETE FROM berka_bank_clean.trans;
DELETE FROM berka_bank_clean.`order`;
DELETE FROM berka_bank_clean.loan;
DELETE FROM berka_bank_clean.card;
DELETE FROM berka_bank_clean.disp;
DELETE FROM berka_bank_clean.account;
DELETE FROM berka_bank_clean.client;
DELETE FROM berka_bank_clean.district;

INSERT INTO berka_bank_clean.district (
    district_id, district_name, region, inhabitants,
    munic_lt_499, munic_500_1999, munic_2000_9999, munic_gt_10000,
    cities_count, urban_ratio, avg_salary, unemployment_rate_95,
    unemployment_rate_96, entrepreneurs_per_1000, crimes_95, crimes_96
)
SELECT
    CAST(NULLIF(TRIM(A1), '') AS UNSIGNED),
    NULLIF(TRIM(A2), ''),
    NULLIF(TRIM(A3), ''),
    CAST(NULLIF(NULLIF(TRIM(A4), ''), '?') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(A5), ''), '?') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(A6), ''), '?') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(A7), ''), '?') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(A8), ''), '?') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(A9), ''), '?') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(A10), ''), '?') AS DECIMAL(8,2)),
    CAST(NULLIF(NULLIF(TRIM(A11), ''), '?') AS DECIMAL(12,2)),
    CAST(NULLIF(NULLIF(TRIM(A12), ''), '?') AS DECIMAL(8,2)),
    CAST(NULLIF(NULLIF(TRIM(A13), ''), '?') AS DECIMAL(8,2)),
    CAST(NULLIF(NULLIF(TRIM(A14), ''), '?') AS DECIMAL(8,2)),
    CAST(NULLIF(NULLIF(TRIM(A15), ''), '?') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(A16), ''), '?') AS UNSIGNED)
FROM berka_bank_raw.district;

INSERT INTO berka_bank_clean.account (account_id, district_id, frequency, account_date)
SELECT
    CAST(NULLIF(TRIM(account_id), '') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(district_id), ''), '?') AS UNSIGNED),
    CASE TRIM(frequency)
        WHEN 'POPLATEK MESICNE' THEN 'Monthly Issuance'
        WHEN 'POPLATEK TYDNE' THEN 'Weekly Issuance'
        WHEN 'POPLATEK PO OBRATU' THEN 'Issuance After Transaction'
        ELSE NULLIF(TRIM(frequency), '')
    END,
    STR_TO_DATE(NULLIF(TRIM(date), ''), '%y%m%d')
FROM berka_bank_raw.account;

INSERT INTO berka_bank_clean.client (
    client_id, birth_number, district_id, birth_date, gender, age_as_of_1999
)
SELECT
    CAST(NULLIF(TRIM(client_id), '') AS UNSIGNED),
    NULLIF(TRIM(birth_number), ''),
    CAST(NULLIF(NULLIF(TRIM(district_id), ''), '?') AS UNSIGNED),
    parsed.birth_date,
    CASE
        WHEN CAST(SUBSTRING(TRIM(c.birth_number), 3, 2) AS UNSIGNED) > 50
            THEN 'Female'
        ELSE 'Male'
    END,
    TIMESTAMPDIFF(YEAR, parsed.birth_date, '1999-12-31')
FROM berka_bank_raw.client c
CROSS JOIN LATERAL (
    SELECT STR_TO_DATE(
        CONCAT(
            '19',
            LEFT(TRIM(c.birth_number), 2),
            LPAD(
                CASE
                    WHEN CAST(SUBSTRING(TRIM(c.birth_number), 3, 2) AS UNSIGNED) > 50
                        THEN CAST(SUBSTRING(TRIM(c.birth_number), 3, 2) AS UNSIGNED) - 50
                    ELSE CAST(SUBSTRING(TRIM(c.birth_number), 3, 2) AS UNSIGNED)
                END,
                2,
                '0'
            ),
            RIGHT(TRIM(c.birth_number), 2)
        ),
        '%Y%m%d'
    ) AS birth_date
) AS parsed;

INSERT INTO berka_bank_clean.disp (disp_id, client_id, account_id, type)
SELECT
    CAST(NULLIF(TRIM(disp_id), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(client_id), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(account_id), '') AS UNSIGNED),
    CASE UPPER(TRIM(type))
        WHEN 'OWNER' THEN 'OWNER'
        WHEN 'DISPONENT' THEN 'DISPONENT'
        ELSE NULLIF(UPPER(TRIM(type)), '')
    END
FROM berka_bank_raw.disp;

INSERT INTO berka_bank_clean.loan (
    loan_id, account_id, loan_date, amount, duration, payments, status, loan_health
)
SELECT
    CAST(NULLIF(TRIM(loan_id), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(account_id), '') AS UNSIGNED),
    STR_TO_DATE(NULLIF(TRIM(date), ''), '%y%m%d'),
    CAST(NULLIF(NULLIF(TRIM(amount), ''), '?') AS DECIMAL(12,2)),
    CAST(NULLIF(NULLIF(TRIM(duration), ''), '?') AS UNSIGNED),
    CAST(NULLIF(NULLIF(TRIM(payments), ''), '?') AS DECIMAL(12,2)),
    CASE UPPER(TRIM(status))
        WHEN 'A' THEN 'Finished Paid'
        WHEN 'B' THEN 'Finished Defaulted'
        WHEN 'C' THEN 'Running OK'
        WHEN 'D' THEN 'Running In Debt'
        ELSE NULLIF(UPPER(TRIM(status)), '')
    END,
    CASE UPPER(TRIM(status))
        WHEN 'A' THEN 'Good'
        WHEN 'C' THEN 'Good'
        WHEN 'B' THEN 'Bad'
        WHEN 'D' THEN 'Bad'
        ELSE NULL
    END
FROM berka_bank_raw.loan;

INSERT INTO berka_bank_clean.card (card_id, disp_id, type, issued_date)
SELECT
    CAST(NULLIF(TRIM(card_id), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(disp_id), '') AS UNSIGNED),
    CASE LOWER(TRIM(type))
        WHEN 'junior' THEN 'junior'
        WHEN 'classic' THEN 'classic'
        WHEN 'gold' THEN 'gold'
        ELSE NULLIF(LOWER(TRIM(type)), '')
    END,
    STR_TO_DATE(LEFT(NULLIF(TRIM(issued), ''), 6), '%y%m%d')
FROM berka_bank_raw.card;

INSERT INTO berka_bank_clean.`order` (
    order_id, account_id, bank_to, account_to, amount, k_symbol
)
SELECT
    CAST(NULLIF(TRIM(order_id), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(account_id), '') AS UNSIGNED),
    NULLIF(TRIM(bank_to), ''),
    NULLIF(TRIM(account_to), ''),
    CAST(NULLIF(NULLIF(TRIM(amount), ''), '?') AS DECIMAL(12,2)),
    CASE UPPER(TRIM(k_symbol))
        WHEN 'POJISTNE' THEN 'Insurance Payment'
        WHEN 'SIPO' THEN 'Household Payment'
        WHEN 'LEASING' THEN 'Leasing'
        WHEN 'UVER' THEN 'Loan Payment'
        ELSE NULLIF(TRIM(k_symbol), '')
    END
FROM berka_bank_raw.`order`;

INSERT INTO berka_bank_clean.trans (
    trans_id, account_id, trans_date, transaction_type, operation,
    amount, balance, k_symbol, bank, account
)
SELECT
    CAST(NULLIF(TRIM(trans_id), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(account_id), '') AS UNSIGNED),
    STR_TO_DATE(NULLIF(TRIM(date), ''), '%y%m%d'),
    CASE UPPER(TRIM(type))
        WHEN 'PRIJEM' THEN 'Credit'
        WHEN 'VYDAJ' THEN 'Withdrawal'
        WHEN 'VYBER' THEN 'Cash Withdrawal'
        ELSE NULLIF(TRIM(type), '')
    END,
    CASE UPPER(TRIM(operation))
        WHEN 'VYBER KARTOU' THEN 'Credit Card Withdrawal'
        WHEN 'VKLAD' THEN 'Credit in Cash'
        WHEN 'PREVOD Z UCTU' THEN 'Collection from Another Bank'
        WHEN 'VYBER' THEN 'Withdrawal in Cash'
        WHEN 'PREVOD NA UCET' THEN 'Remittance to Another Bank'
        ELSE NULLIF(TRIM(operation), '')
    END,
    CAST(NULLIF(NULLIF(TRIM(amount), ''), '?') AS DECIMAL(12,2)),
    CAST(NULLIF(NULLIF(TRIM(balance), ''), '?') AS DECIMAL(12,2)),
    CASE UPPER(TRIM(k_symbol))
        WHEN 'POJISTNE' THEN 'Insurance Payment'
        WHEN 'SLUZBY' THEN 'Statement Payment'
        WHEN 'UROK' THEN 'Interest Credited'
        WHEN 'SANKC. UROK' THEN 'Sanction Interest'
        WHEN 'SIPO' THEN 'Household'
        WHEN 'DUCHOD' THEN 'Old-Age Pension'
        WHEN 'UVER' THEN 'Loan Payment'
        ELSE NULLIF(TRIM(k_symbol), '')
    END,
    NULLIF(TRIM(bank), ''),
    NULLIF(TRIM(account), '')
FROM berka_bank_raw.trans;

COMMIT;
SET SQL_SAFE_UPDATES = @phase3_previous_safe_updates;

-- 8) Exact before/after row-count comparison. Every match column should be 1.
SELECT 'account' AS table_name,
       (SELECT COUNT(*) FROM berka_bank_raw.account) AS raw_rows,
       (SELECT COUNT(*) FROM berka_bank_clean.account) AS clean_rows,
       (SELECT COUNT(*) FROM berka_bank_raw.account) =
       (SELECT COUNT(*) FROM berka_bank_clean.account) AS row_counts_match
UNION ALL
SELECT 'card',
       (SELECT COUNT(*) FROM berka_bank_raw.card),
       (SELECT COUNT(*) FROM berka_bank_clean.card),
       (SELECT COUNT(*) FROM berka_bank_raw.card) =
       (SELECT COUNT(*) FROM berka_bank_clean.card)
UNION ALL
SELECT 'client',
       (SELECT COUNT(*) FROM berka_bank_raw.client),
       (SELECT COUNT(*) FROM berka_bank_clean.client),
       (SELECT COUNT(*) FROM berka_bank_raw.client) =
       (SELECT COUNT(*) FROM berka_bank_clean.client)
UNION ALL
SELECT 'disp',
       (SELECT COUNT(*) FROM berka_bank_raw.disp),
       (SELECT COUNT(*) FROM berka_bank_clean.disp),
       (SELECT COUNT(*) FROM berka_bank_raw.disp) =
       (SELECT COUNT(*) FROM berka_bank_clean.disp)
UNION ALL
SELECT 'district',
       (SELECT COUNT(*) FROM berka_bank_raw.district),
       (SELECT COUNT(*) FROM berka_bank_clean.district),
       (SELECT COUNT(*) FROM berka_bank_raw.district) =
       (SELECT COUNT(*) FROM berka_bank_clean.district)
UNION ALL
SELECT 'loan',
       (SELECT COUNT(*) FROM berka_bank_raw.loan),
       (SELECT COUNT(*) FROM berka_bank_clean.loan),
       (SELECT COUNT(*) FROM berka_bank_raw.loan) =
       (SELECT COUNT(*) FROM berka_bank_clean.loan)
UNION ALL
SELECT 'order',
       (SELECT COUNT(*) FROM berka_bank_raw.`order`),
       (SELECT COUNT(*) FROM berka_bank_clean.`order`),
       (SELECT COUNT(*) FROM berka_bank_raw.`order`) =
       (SELECT COUNT(*) FROM berka_bank_clean.`order`)
UNION ALL
SELECT 'trans',
       (SELECT COUNT(*) FROM berka_bank_raw.trans),
       (SELECT COUNT(*) FROM berka_bank_clean.trans),
       (SELECT COUNT(*) FROM berka_bank_raw.trans) =
       (SELECT COUNT(*) FROM berka_bank_clean.trans)
ORDER BY table_name;

