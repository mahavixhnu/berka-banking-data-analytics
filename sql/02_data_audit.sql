USE berka_bank_raw;

-- Phase 2 baseline audit. Read-only: source rows are not changed.

-- 1) Exact row counts.
SELECT 'account' AS table_name, COUNT(*) AS row_count FROM account
UNION ALL SELECT 'card', COUNT(*) FROM card
UNION ALL SELECT 'client', COUNT(*) FROM client
UNION ALL SELECT 'disp', COUNT(*) FROM disp
UNION ALL SELECT 'district', COUNT(*) FROM district
UNION ALL SELECT 'loan', COUNT(*) FROM loan
UNION ALL SELECT 'order', COUNT(*) FROM `order`
UNION ALL SELECT 'trans', COUNT(*) FROM trans
ORDER BY table_name;

-- 2) Candidate primary-key checks. Raw tables do not receive constraints yet.
SELECT 'account' AS table_name, 'account_id' AS key_column, COUNT(*) AS row_count,
       SUM(account_id IS NULL OR TRIM(account_id) = '') AS missing_key_rows,
       COUNT(DISTINCT NULLIF(TRIM(account_id), '')) AS distinct_nonblank_keys,
       COUNT(*) - SUM(account_id IS NULL OR TRIM(account_id) = '')
                - COUNT(DISTINCT NULLIF(TRIM(account_id), '')) AS duplicate_excess_rows
FROM account
UNION ALL
SELECT 'card', 'card_id', COUNT(*), SUM(card_id IS NULL OR TRIM(card_id) = ''),
       COUNT(DISTINCT NULLIF(TRIM(card_id), '')),
       COUNT(*) - SUM(card_id IS NULL OR TRIM(card_id) = '')
                - COUNT(DISTINCT NULLIF(TRIM(card_id), ''))
FROM card
UNION ALL
SELECT 'client', 'client_id', COUNT(*), SUM(client_id IS NULL OR TRIM(client_id) = ''),
       COUNT(DISTINCT NULLIF(TRIM(client_id), '')),
       COUNT(*) - SUM(client_id IS NULL OR TRIM(client_id) = '')
                - COUNT(DISTINCT NULLIF(TRIM(client_id), ''))
FROM client
UNION ALL
SELECT 'disp', 'disp_id', COUNT(*), SUM(disp_id IS NULL OR TRIM(disp_id) = ''),
       COUNT(DISTINCT NULLIF(TRIM(disp_id), '')),
       COUNT(*) - SUM(disp_id IS NULL OR TRIM(disp_id) = '')
                - COUNT(DISTINCT NULLIF(TRIM(disp_id), ''))
FROM disp
UNION ALL
SELECT 'district', 'A1', COUNT(*), SUM(A1 IS NULL OR TRIM(A1) = ''),
       COUNT(DISTINCT NULLIF(TRIM(A1), '')),
       COUNT(*) - SUM(A1 IS NULL OR TRIM(A1) = '')
                - COUNT(DISTINCT NULLIF(TRIM(A1), ''))
FROM district
UNION ALL
SELECT 'loan', 'loan_id', COUNT(*), SUM(loan_id IS NULL OR TRIM(loan_id) = ''),
       COUNT(DISTINCT NULLIF(TRIM(loan_id), '')),
       COUNT(*) - SUM(loan_id IS NULL OR TRIM(loan_id) = '')
                - COUNT(DISTINCT NULLIF(TRIM(loan_id), ''))
FROM loan
UNION ALL
SELECT 'order', 'order_id', COUNT(*), SUM(order_id IS NULL OR TRIM(order_id) = ''),
       COUNT(DISTINCT NULLIF(TRIM(order_id), '')),
       COUNT(*) - SUM(order_id IS NULL OR TRIM(order_id) = '')
                - COUNT(DISTINCT NULLIF(TRIM(order_id), ''))
FROM `order`
UNION ALL
SELECT 'trans', 'trans_id', COUNT(*), SUM(trans_id IS NULL OR TRIM(trans_id) = ''),
       COUNT(DISTINCT NULLIF(TRIM(trans_id), '')),
       COUNT(*) - SUM(trans_id IS NULL OR TRIM(trans_id) = '')
                - COUNT(DISTINCT NULLIF(TRIM(trans_id), ''))
FROM trans
ORDER BY table_name;

-- 3) Null, blank, and '?' values for every column in every raw table.
SET SESSION group_concat_max_len = 1000000;

SELECT GROUP_CONCAT(
    CONCAT(
        'SELECT ', QUOTE(TABLE_NAME), ' AS table_name, ',
        QUOTE(COLUMN_NAME), ' AS column_name, ',
        'SUM(CASE WHEN ', CHAR(96), COLUMN_NAME, CHAR(96),
            ' IS NULL THEN 1 ELSE 0 END) AS null_rows, ',
        'SUM(CASE WHEN ', CHAR(96), COLUMN_NAME, CHAR(96),
            ' IS NOT NULL AND TRIM(', CHAR(96), COLUMN_NAME, CHAR(96),
            ') = ', QUOTE(''), ' THEN 1 ELSE 0 END) AS blank_rows, ',
        'SUM(CASE WHEN ', CHAR(96), COLUMN_NAME, CHAR(96),
            ' IS NOT NULL AND TRIM(', CHAR(96), COLUMN_NAME, CHAR(96),
            ') = ', QUOTE('?'), ' THEN 1 ELSE 0 END) AS question_mark_rows ',
        'FROM ', CHAR(96), TABLE_SCHEMA, CHAR(96), '.',
            CHAR(96), TABLE_NAME, CHAR(96)
    )
    ORDER BY TABLE_NAME, ORDINAL_POSITION
    SEPARATOR ' UNION ALL '
)
INTO @audit_missing_values_sql
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'berka_bank_raw';

PREPARE audit_missing_values_stmt FROM @audit_missing_values_sql;
EXECUTE audit_missing_values_stmt;
DEALLOCATE PREPARE audit_missing_values_stmt;

-- 4) Malformed date values.
-- account/loan/trans use YYMMDD. card.issued uses YYMMDD 00:00:00.
SELECT 'account.date' AS field_name, COUNT(*) AS malformed_rows
FROM account
WHERE date IS NULL OR TRIM(date) IN ('', '?')
   OR TRIM(date) NOT REGEXP '^[0-9]{6}$'
   OR STR_TO_DATE(TRIM(date), '%y%m%d') IS NULL
UNION ALL
SELECT 'loan.date', COUNT(*)
FROM loan
WHERE date IS NULL OR TRIM(date) IN ('', '?')
   OR TRIM(date) NOT REGEXP '^[0-9]{6}$'
   OR STR_TO_DATE(TRIM(date), '%y%m%d') IS NULL
UNION ALL
SELECT 'trans.date', COUNT(*)
FROM trans
WHERE date IS NULL OR TRIM(date) IN ('', '?')
   OR TRIM(date) NOT REGEXP '^[0-9]{6}$'
   OR STR_TO_DATE(TRIM(date), '%y%m%d') IS NULL
UNION ALL
SELECT 'card.issued', COUNT(*)
FROM card
WHERE issued IS NULL OR TRIM(issued) IN ('', '?')
   OR TRIM(issued) NOT REGEXP '^[0-9]{6} 00:00:00$'
   OR STR_TO_DATE(LEFT(TRIM(issued), 6), '%y%m%d') IS NULL
ORDER BY field_name;

-- 5) Encoded six-digit client birth numbers.
SELECT COUNT(*) AS total_clients,
       SUM(birth_number IS NULL OR TRIM(birth_number) = '') AS missing_birth_number,
       SUM(TRIM(birth_number) REGEXP '^[0-9]{6}$') AS six_digit_values,
       SUM(birth_number IS NOT NULL AND TRIM(birth_number) <> ''
           AND TRIM(birth_number) NOT REGEXP '^[0-9]{6}$') AS invalid_format_values,
       SUM(TRIM(birth_number) REGEXP '^[0-9]{6}$'
           AND SUBSTRING(TRIM(birth_number), 3, 2)
               REGEXP '^(0[1-9]|1[0-2]|5[1-9]|6[0-2])$') AS valid_month_codes,
       SUM(TRIM(birth_number) REGEXP '^[0-9]{6}$'
           AND SUBSTRING(TRIM(birth_number), 3, 2)
               NOT REGEXP '^(0[1-9]|1[0-2]|5[1-9]|6[0-2])$') AS invalid_month_codes
FROM client;

SELECT SUBSTRING(TRIM(birth_number), 3, 2) AS encoded_month,
       COUNT(*) AS client_count
FROM client
WHERE TRIM(birth_number) REGEXP '^[0-9]{6}$'
GROUP BY SUBSTRING(TRIM(birth_number), 3, 2)
ORDER BY encoded_month;

-- 6) Distinct categorical values and their counts before translation.
SELECT 'account.frequency' AS source_field, COALESCE(frequency, '<NULL>') AS raw_value,
       COUNT(*) AS row_count FROM account GROUP BY frequency
UNION ALL
SELECT 'trans.type', COALESCE(type, '<NULL>'), COUNT(*) FROM trans GROUP BY type
UNION ALL
SELECT 'trans.operation', COALESCE(operation, '<NULL>'), COUNT(*) FROM trans GROUP BY operation
UNION ALL
SELECT 'trans.k_symbol', COALESCE(k_symbol, '<NULL>'), COUNT(*) FROM trans GROUP BY k_symbol
UNION ALL
SELECT 'order.k_symbol', COALESCE(k_symbol, '<NULL>'), COUNT(*) FROM `order` GROUP BY k_symbol
UNION ALL
SELECT 'loan.status', COALESCE(status, '<NULL>'), COUNT(*) FROM loan GROUP BY status
ORDER BY source_field, raw_value;

-- 7) Orphan foreign-key candidates. Blank, NULL, and '?' values are counted separately above.
SELECT 'account.district_id -> district.A1' AS relationship_name,
       COUNT(*) AS orphan_rows
FROM account a
WHERE a.district_id IS NOT NULL AND TRIM(a.district_id) NOT IN ('', '?')
  AND NOT EXISTS (SELECT 1 FROM district d WHERE TRIM(d.A1) = TRIM(a.district_id))
UNION ALL
SELECT 'client.district_id -> district.A1', COUNT(*)
FROM client c
WHERE c.district_id IS NOT NULL AND TRIM(c.district_id) NOT IN ('', '?')
  AND NOT EXISTS (SELECT 1 FROM district d WHERE TRIM(d.A1) = TRIM(c.district_id))
UNION ALL
SELECT 'disp.client_id -> client.client_id', COUNT(*)
FROM disp x
WHERE x.client_id IS NOT NULL AND TRIM(x.client_id) NOT IN ('', '?')
  AND NOT EXISTS (SELECT 1 FROM client c WHERE TRIM(c.client_id) = TRIM(x.client_id))
UNION ALL
SELECT 'disp.account_id -> account.account_id', COUNT(*)
FROM disp x
WHERE x.account_id IS NOT NULL AND TRIM(x.account_id) NOT IN ('', '?')
  AND NOT EXISTS (SELECT 1 FROM account a WHERE TRIM(a.account_id) = TRIM(x.account_id))
UNION ALL
SELECT 'card.disp_id -> disp.disp_id', COUNT(*)
FROM card x
WHERE x.disp_id IS NOT NULL AND TRIM(x.disp_id) NOT IN ('', '?')
  AND NOT EXISTS (SELECT 1 FROM disp d WHERE TRIM(d.disp_id) = TRIM(x.disp_id))
UNION ALL
SELECT 'loan.account_id -> account.account_id', COUNT(*)
FROM loan l
WHERE l.account_id IS NOT NULL AND TRIM(l.account_id) NOT IN ('', '?')
  AND NOT EXISTS (SELECT 1 FROM account a WHERE TRIM(a.account_id) = TRIM(l.account_id))
UNION ALL
SELECT 'order.account_id -> account.account_id', COUNT(*)
FROM `order` o
WHERE o.account_id IS NOT NULL AND TRIM(o.account_id) NOT IN ('', '?')
  AND NOT EXISTS (SELECT 1 FROM account a WHERE TRIM(a.account_id) = TRIM(o.account_id))
UNION ALL
SELECT 'trans.account_id -> account.account_id', COUNT(*)
FROM trans t
WHERE t.account_id IS NOT NULL AND TRIM(t.account_id) NOT IN ('', '?')
  AND NOT EXISTS (SELECT 1 FROM account a WHERE TRIM(a.account_id) = TRIM(t.account_id))
ORDER BY relationship_name;

