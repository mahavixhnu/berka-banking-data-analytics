USE berka_bank_clean;

-- Idempotently add clean-table primary keys, foreign keys, and required indexes.
-- Each operation checks INFORMATION_SCHEMA before issuing DDL.
SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='account' AND constraint_type='PRIMARY KEY'), 'SELECT ''Primary key for account already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`account` ADD PRIMARY KEY (`account_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='card' AND constraint_type='PRIMARY KEY'), 'SELECT ''Primary key for card already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`card` ADD PRIMARY KEY (`card_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='client' AND constraint_type='PRIMARY KEY'), 'SELECT ''Primary key for client already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`client` ADD PRIMARY KEY (`client_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='disp' AND constraint_type='PRIMARY KEY'), 'SELECT ''Primary key for disp already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`disp` ADD PRIMARY KEY (`disp_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='district' AND constraint_type='PRIMARY KEY'), 'SELECT ''Primary key for district already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`district` ADD PRIMARY KEY (`district_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='loan' AND constraint_type='PRIMARY KEY'), 'SELECT ''Primary key for loan already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`loan` ADD PRIMARY KEY (`loan_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='order' AND constraint_type='PRIMARY KEY'), 'SELECT ''Primary key for order already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`order` ADD PRIMARY KEY (`order_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='trans' AND constraint_type='PRIMARY KEY'), 'SELECT ''Primary key for trans already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`trans` ADD PRIMARY KEY (`trans_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='account' AND constraint_name='fk_account_district' AND constraint_type='FOREIGN KEY'), 'SELECT ''Foreign key fk_account_district already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`account` ADD CONSTRAINT `fk_account_district` FOREIGN KEY (`district_id`) REFERENCES `berka_bank_clean`.`district` (`district_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='client' AND constraint_name='fk_client_district' AND constraint_type='FOREIGN KEY'), 'SELECT ''Foreign key fk_client_district already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`client` ADD CONSTRAINT `fk_client_district` FOREIGN KEY (`district_id`) REFERENCES `berka_bank_clean`.`district` (`district_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='disp' AND constraint_name='fk_disp_client' AND constraint_type='FOREIGN KEY'), 'SELECT ''Foreign key fk_disp_client already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`disp` ADD CONSTRAINT `fk_disp_client` FOREIGN KEY (`client_id`) REFERENCES `berka_bank_clean`.`client` (`client_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='disp' AND constraint_name='fk_disp_account' AND constraint_type='FOREIGN KEY'), 'SELECT ''Foreign key fk_disp_account already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`disp` ADD CONSTRAINT `fk_disp_account` FOREIGN KEY (`account_id`) REFERENCES `berka_bank_clean`.`account` (`account_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='card' AND constraint_name='fk_card_disp' AND constraint_type='FOREIGN KEY'), 'SELECT ''Foreign key fk_card_disp already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`card` ADD CONSTRAINT `fk_card_disp` FOREIGN KEY (`disp_id`) REFERENCES `berka_bank_clean`.`disp` (`disp_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='loan' AND constraint_name='fk_loan_account' AND constraint_type='FOREIGN KEY'), 'SELECT ''Foreign key fk_loan_account already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`loan` ADD CONSTRAINT `fk_loan_account` FOREIGN KEY (`account_id`) REFERENCES `berka_bank_clean`.`account` (`account_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='order' AND constraint_name='fk_order_account' AND constraint_type='FOREIGN KEY'), 'SELECT ''Foreign key fk_order_account already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`order` ADD CONSTRAINT `fk_order_account` FOREIGN KEY (`account_id`) REFERENCES `berka_bank_clean`.`account` (`account_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_schema='berka_bank_clean' AND table_name='trans' AND constraint_name='fk_trans_account' AND constraint_type='FOREIGN KEY'), 'SELECT ''Foreign key fk_trans_account already exists'' AS status', 'ALTER TABLE `berka_bank_clean`.`trans` ADD CONSTRAINT `fk_trans_account` FOREIGN KEY (`account_id`) REFERENCES `berka_bank_clean`.`account` (`account_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.statistics WHERE table_schema='berka_bank_clean' AND table_name='trans' AND index_name='ix_trans_account_date'), 'SELECT ''Index ix_trans_account_date already exists'' AS status', 'CREATE INDEX `ix_trans_account_date` ON `berka_bank_clean`.`trans` (`account_id`, `trans_date`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;

SELECT IF(EXISTS (SELECT 1 FROM information_schema.statistics WHERE table_schema='berka_bank_clean' AND table_name='disp' AND index_name='ix_disp_account_client'), 'SELECT ''Index ix_disp_account_client already exists'' AS status', 'CREATE INDEX `ix_disp_account_client` ON `berka_bank_clean`.`disp` (`account_id`, `client_id`)') INTO @phase4_ddl;
PREPARE phase4_stmt FROM @phase4_ddl;
EXECUTE phase4_stmt;
DEALLOCATE PREPARE phase4_stmt;


