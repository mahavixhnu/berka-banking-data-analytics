# Berka Banking Dataset — Raw Audit Baseline

Audit run date: 2026-11-29

## Raw ingestion row counts

| Raw table | Rows loaded |
|---|---:|
| account | 4,500 |
| card | 892 |
| client | 5,369 |
| disp | 5,369 |
| district | 77 |
| loan | 682 |
| order | 6,471 |
| trans | 1,056,320 |

All eight database counts matched the CSV source row counts during Phase 1 ingestion.

## Phase 3 clean row-count reconciliation

| table_name | raw_rows | clean_rows | row_counts_match |
|---|---:|---:|---:|
| account | 4,500 | 4,500 | 1 |
| card | 892 | 892 | 1 |
| client | 5,369 | 5,369 | 1 |
| disp | 5,369 | 5,369 | 1 |
| district | 77 | 77 | 1 |
| loan | 682 | 682 | 1 |
| order | 6,471 | 6,471 | 1 |
| trans | 1,056,320 | 1,056,320 | 1 |
## Phase 2 audit outputs

Paste each Workbench result grid under the matching heading. Preserve the copied tabular output inside a ```text code block.

### Exact raw row counts

| table_name | row_count |
|---|---:|
| account | 4,500 |
| card | 892 |
| client | 5,369 |
| disp | 5,369 |
| district | 77 |
| loan | 682 |
| order | 6,471 |
| trans | 1,056,320 |

### Duplicate key candidates

| table_name | key_column | row_count | missing_key_rows | distinct_nonblank_keys | duplicate_excess_rows |
|---|---|---:|---:|---:|---:|
| account | account_id | 4,500 | 0 | 4,500 | 0 |
| card | card_id | 892 | 0 | 892 | 0 |
| client | client_id | 5,369 | 0 | 5,369 | 0 |
| disp | disp_id | 5,369 | 0 | 5,369 | 0 |
| district | A1 | 77 | 0 | 77 | 0 |
| loan | loan_id | 682 | 0 | 682 | 0 |
| order | order_id | 6,471 | 0 | 6,471 | 0 |
| trans | trans_id | 1,056,320 | 0 | 1,056,320 | 0 |

### Null, blank, and question-mark counts

| table_name | column_name | null_rows | blank_rows | question_mark_rows |
|---|---|---:|---:|---:|
| account | account_id | 0 | 0 | 0 |
| account | district_id | 0 | 0 | 0 |
| account | frequency | 0 | 0 | 0 |
| account | date | 0 | 0 | 0 |
| card | card_id | 0 | 0 | 0 |
| card | disp_id | 0 | 0 | 0 |
| card | type | 0 | 0 | 0 |
| card | issued | 0 | 0 | 0 |
| client | client_id | 0 | 0 | 0 |
| client | birth_number | 0 | 0 | 0 |
| client | district_id | 0 | 0 | 0 |
| disp | disp_id | 0 | 0 | 0 |
| disp | client_id | 0 | 0 | 0 |
| disp | account_id | 0 | 0 | 0 |
| disp | type | 0 | 0 | 0 |
| district | A1 | 0 | 0 | 0 |
| district | A2 | 0 | 0 | 0 |
| district | A3 | 0 | 0 | 0 |
| district | A4 | 0 | 0 | 0 |
| district | A5 | 0 | 0 | 0 |
| district | A6 | 0 | 0 | 0 |
| district | A7 | 0 | 0 | 0 |
| district | A8 | 0 | 0 | 0 |
| district | A9 | 0 | 0 | 0 |
| district | A10 | 0 | 0 | 0 |
| district | A11 | 0 | 0 | 0 |
| district | A12 | 0 | 0 | 1 |
| district | A13 | 0 | 0 | 0 |
| district | A14 | 0 | 0 | 0 |
| district | A15 | 0 | 0 | 1 |
| district | A16 | 0 | 0 | 0 |
| loan | loan_id | 0 | 0 | 0 |
| loan | account_id | 0 | 0 | 0 |
| loan | date | 0 | 0 | 0 |
| loan | amount | 0 | 0 | 0 |
| loan | duration | 0 | 0 | 0 |
| loan | payments | 0 | 0 | 0 |
| loan | status | 0 | 0 | 0 |
| order | order_id | 0 | 0 | 0 |
| order | account_id | 0 | 0 | 0 |
| order | bank_to | 0 | 0 | 0 |
| order | account_to | 0 | 0 | 0 |
| order | amount | 0 | 0 | 0 |
| order | k_symbol | 0 | 1,379 | 0 |
| trans | trans_id | 0 | 0 | 0 |
| trans | account_id | 0 | 0 | 0 |
| trans | date | 0 | 0 | 0 |
| trans | type | 0 | 0 | 0 |
| trans | operation | 0 | 183,114 | 0 |
| trans | amount | 0 | 0 | 0 |
| trans | balance | 0 | 0 | 0 |
| trans | k_symbol | 0 | 535,314 | 0 |
| trans | bank | 0 | 782,812 | 0 |
| trans | account | 0 | 760,931 | 0 |

### Malformed dates

| field_name | malformed_rows |
|---|---:|
| account.date | 0 |
| card.issued | 0 |
| loan.date | 0 |
| trans.date | 0 |

### Birth number pattern summary

| total_clients | missing_birth_number | six_digit_values | invalid_format_values | valid_month_codes | invalid_month_codes |
|---:|---:|---:|---:|---:|---:|
| 5,369 | 0 | 5,369 | 0 | 5,369 | 0 |

### Encoded birth month distribution

| encoded_month | client_count |
|---|---:|
| 01 | 233 |
| 02 | 236 |
| 03 | 218 |
| 04 | 223 |
| 05 | 246 |
| 06 | 217 |
| 07 | 239 |
| 08 | 232 |
| 09 | 209 |
| 10 | 231 |
| 11 | 216 |
| 12 | 224 |
| 51 | 221 |
| 52 | 192 |
| 53 | 209 |
| 54 | 225 |
| 55 | 221 |
| 56 | 195 |
| 57 | 226 |
| 58 | 238 |
| 59 | 260 |
| 60 | 235 |
| 61 | 210 |
| 62 | 213 |

### Raw category values

In this transcription, an empty string is shown as [empty] and a single space as [space].

| source_field | raw_value | row_count |
|---|---|---:|
| account.frequency | POPLATEK MESICNE | 4,167 |
| account.frequency | POPLATEK PO OBRATU | 93 |
| account.frequency | POPLATEK TYDNE | 240 |
| loan.status | A | 203 |
| loan.status | B | 31 |
| loan.status | C | 403 |
| loan.status | D | 45 |
| order.k_symbol | [space] | 1,379 |
| order.k_symbol | LEASING | 341 |
| order.k_symbol | POJISTNE | 532 |
| order.k_symbol | SIPO | 3,502 |
| order.k_symbol | UVER | 717 |
| trans.k_symbol | [empty] | 481,881 |
| trans.k_symbol | [space] | 53,433 |
| trans.k_symbol | DUCHOD | 30,338 |
| trans.k_symbol | POJISTNE | 18,500 |
| trans.k_symbol | SANKC. UROK | 1,577 |
| trans.k_symbol | SIPO | 118,065 |
| trans.k_symbol | SLUZBY | 155,832 |
| trans.k_symbol | UROK | 183,114 |
| trans.k_symbol | UVER | 13,580 |
| trans.operation | [empty] | 183,114 |
| trans.operation | PREVOD NA UCET | 208,283 |
| trans.operation | PREVOD Z UCTU | 65,226 |
| trans.operation | VKLAD | 156,743 |
| trans.operation | VYBER | 434,918 |
| trans.operation | VYBER KARTOU | 8,036 |
| trans.type | PRIJEM | 405,083 |
| trans.type | VYBER | 16,666 |
| trans.type | VYDAJ | 634,571 |

### Orphan reference checks

| relationship_name | orphan_rows |
|---|---:|
| account.district_id -> district.A1 | 0 |
| card.disp_id -> disp.disp_id | 0 |
| client.district_id -> district.A1 | 0 |
| disp.account_id -> account.account_id | 0 |
| disp.client_id -> client.client_id | 0 |
| loan.account_id -> account.account_id | 0 |
| order.account_id -> account.account_id | 0 |
| trans.account_id -> account.account_id | 0 |

## Phase 4 automated quality validation

| Validation group | Checks | Total failed_rows |
|---|---:|---:|
| Null primary keys | 8 | 0 |
| Duplicate primary keys | 8 | 0 |
| Orphan foreign keys | 8 | 0 |
| Negative loan amounts | 1 | 0 |
| Invalid genders | 1 | 0 |
| Future birth dates | 1 | 0 |
| Loan dates before account creation | 1 | 0 |
| **Total** | **28** | **0** |

All 28 validation checks returned failed_rows = 0 in MySQL Workbench.
