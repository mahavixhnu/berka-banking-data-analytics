USE berka_bank_clean;

-- Each test returns a test name and failed_rows. Every failed_rows target is 0.
SELECT 'Null PK: account.account_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`account` WHERE `account_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Duplicate PK: account.account_id' AS test_name, (SELECT COUNT(*) FROM (SELECT `account_id` FROM `berka_bank_clean`.`account` GROUP BY `account_id` HAVING COUNT(*) > 1) AS d) AS failed_rows
UNION ALL
SELECT 'Null PK: card.card_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`card` WHERE `card_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Duplicate PK: card.card_id' AS test_name, (SELECT COUNT(*) FROM (SELECT `card_id` FROM `berka_bank_clean`.`card` GROUP BY `card_id` HAVING COUNT(*) > 1) AS d) AS failed_rows
UNION ALL
SELECT 'Null PK: client.client_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`client` WHERE `client_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Duplicate PK: client.client_id' AS test_name, (SELECT COUNT(*) FROM (SELECT `client_id` FROM `berka_bank_clean`.`client` GROUP BY `client_id` HAVING COUNT(*) > 1) AS d) AS failed_rows
UNION ALL
SELECT 'Null PK: disp.disp_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`disp` WHERE `disp_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Duplicate PK: disp.disp_id' AS test_name, (SELECT COUNT(*) FROM (SELECT `disp_id` FROM `berka_bank_clean`.`disp` GROUP BY `disp_id` HAVING COUNT(*) > 1) AS d) AS failed_rows
UNION ALL
SELECT 'Null PK: district.district_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`district` WHERE `district_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Duplicate PK: district.district_id' AS test_name, (SELECT COUNT(*) FROM (SELECT `district_id` FROM `berka_bank_clean`.`district` GROUP BY `district_id` HAVING COUNT(*) > 1) AS d) AS failed_rows
UNION ALL
SELECT 'Null PK: loan.loan_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`loan` WHERE `loan_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Duplicate PK: loan.loan_id' AS test_name, (SELECT COUNT(*) FROM (SELECT `loan_id` FROM `berka_bank_clean`.`loan` GROUP BY `loan_id` HAVING COUNT(*) > 1) AS d) AS failed_rows
UNION ALL
SELECT 'Null PK: order.order_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`order` WHERE `order_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Duplicate PK: order.order_id' AS test_name, (SELECT COUNT(*) FROM (SELECT `order_id` FROM `berka_bank_clean`.`order` GROUP BY `order_id` HAVING COUNT(*) > 1) AS d) AS failed_rows
UNION ALL
SELECT 'Null PK: trans.trans_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`trans` WHERE `trans_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Duplicate PK: trans.trans_id' AS test_name, (SELECT COUNT(*) FROM (SELECT `trans_id` FROM `berka_bank_clean`.`trans` GROUP BY `trans_id` HAVING COUNT(*) > 1) AS d) AS failed_rows
UNION ALL
SELECT 'Orphan FK: account.district_id -> district.district_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`account` c LEFT JOIN `berka_bank_clean`.`district` p ON c.`district_id`=p.`district_id` WHERE c.`district_id` IS NOT NULL AND p.`district_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Orphan FK: client.district_id -> district.district_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`client` c LEFT JOIN `berka_bank_clean`.`district` p ON c.`district_id`=p.`district_id` WHERE c.`district_id` IS NOT NULL AND p.`district_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Orphan FK: disp.client_id -> client.client_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`disp` c LEFT JOIN `berka_bank_clean`.`client` p ON c.`client_id`=p.`client_id` WHERE c.`client_id` IS NOT NULL AND p.`client_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Orphan FK: disp.account_id -> account.account_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`disp` c LEFT JOIN `berka_bank_clean`.`account` p ON c.`account_id`=p.`account_id` WHERE c.`account_id` IS NOT NULL AND p.`account_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Orphan FK: card.disp_id -> disp.disp_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`card` c LEFT JOIN `berka_bank_clean`.`disp` p ON c.`disp_id`=p.`disp_id` WHERE c.`disp_id` IS NOT NULL AND p.`disp_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Orphan FK: loan.account_id -> account.account_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`loan` c LEFT JOIN `berka_bank_clean`.`account` p ON c.`account_id`=p.`account_id` WHERE c.`account_id` IS NOT NULL AND p.`account_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Orphan FK: order.account_id -> account.account_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`order` c LEFT JOIN `berka_bank_clean`.`account` p ON c.`account_id`=p.`account_id` WHERE c.`account_id` IS NOT NULL AND p.`account_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Orphan FK: trans.account_id -> account.account_id' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`trans` c LEFT JOIN `berka_bank_clean`.`account` p ON c.`account_id`=p.`account_id` WHERE c.`account_id` IS NOT NULL AND p.`account_id` IS NULL) AS failed_rows
UNION ALL
SELECT 'Negative loan amounts' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`loan` WHERE amount < 0) AS failed_rows
UNION ALL
SELECT 'Invalid genders' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`client` WHERE gender IS NULL OR gender NOT IN ('Male','Female')) AS failed_rows
UNION ALL
SELECT 'Future birth dates' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`client` WHERE birth_date IS NOT NULL AND birth_date > CURRENT_DATE()) AS failed_rows
UNION ALL
SELECT 'Loan dates before account creation' AS test_name, (SELECT COUNT(*) FROM `berka_bank_clean`.`loan` l JOIN `berka_bank_clean`.`account` a ON a.account_id=l.account_id WHERE l.loan_date < a.account_date) AS failed_rows
ORDER BY test_name;

