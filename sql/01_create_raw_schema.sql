CREATE DATABASE IF NOT EXISTS berka_bank_raw
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

CREATE DATABASE IF NOT EXISTS berka_bank_clean
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE berka_bank_raw;

CREATE TABLE IF NOT EXISTS account (
    account_id TEXT,
    district_id TEXT,
    frequency TEXT,
    date TEXT
);

CREATE TABLE IF NOT EXISTS card (
    card_id TEXT,
    disp_id TEXT,
    type TEXT,
    issued TEXT
);

CREATE TABLE IF NOT EXISTS client (
    client_id TEXT,
    birth_number TEXT,
    district_id TEXT
);

CREATE TABLE IF NOT EXISTS disp (
    disp_id TEXT,
    client_id TEXT,
    account_id TEXT,
    type TEXT
);

CREATE TABLE IF NOT EXISTS district (
    A1 TEXT, A2 TEXT, A3 TEXT, A4 TEXT,
    A5 TEXT, A6 TEXT, A7 TEXT, A8 TEXT,
    A9 TEXT, A10 TEXT, A11 TEXT, A12 TEXT,
    A13 TEXT, A14 TEXT, A15 TEXT, A16 TEXT
);

CREATE TABLE IF NOT EXISTS loan (
    loan_id TEXT,
    account_id TEXT,
    date TEXT,
    amount TEXT,
    duration TEXT,
    payments TEXT,
    status TEXT
);

CREATE TABLE IF NOT EXISTS `order` (
    order_id TEXT,
    account_id TEXT,
    bank_to TEXT,
    account_to TEXT,
    amount TEXT,
    k_symbol TEXT
);

CREATE TABLE IF NOT EXISTS trans (
    trans_id TEXT,
    account_id TEXT,
    date TEXT,
    type TEXT,
    operation TEXT,
    amount TEXT,
    balance TEXT,
    k_symbol TEXT,
    bank TEXT,
    account TEXT
);