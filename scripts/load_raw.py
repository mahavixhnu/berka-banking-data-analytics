from __future__ import annotations

import csv
import getpass
from pathlib import Path

import mysql.connector


ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"

TABLES: dict[str, tuple[str, ...]] = {
    "account": ("account_id", "district_id", "frequency", "date"),
    "card": ("card_id", "disp_id", "type", "issued"),
    "client": ("client_id", "birth_number", "district_id"),
    "disp": ("disp_id", "client_id", "account_id", "type"),
    "district": tuple(f"A{i}" for i in range(1, 17)),
    "loan": ("loan_id", "account_id", "date", "amount", "duration", "payments", "status"),
    "order": ("order_id", "account_id", "bank_to", "account_to", "amount", "k_symbol"),
    "trans": (
        "trans_id", "account_id", "date", "type", "operation",
        "amount", "balance", "k_symbol", "bank", "account",
    ),
}


def inspect_csv(path: Path, expected_header: tuple[str, ...]) -> tuple[str, str, str, int]:
    with path.open("rb") as source:
        sample = source.read(65536)

    for encoding in ("utf-8-sig", "cp1250"):
        try:
            decoded = sample.decode(encoding)
        except UnicodeDecodeError:
            continue

        lines = decoded.splitlines()
        if not lines:
            continue

        for delimiter in (";", ","):
            try:
                header = next(csv.reader([lines[0]], delimiter=delimiter))
            except (csv.Error, StopIteration):
                continue

            if tuple(value.strip() for value in header) == expected_header:
                line_terminator = "\r\n" if "\r\n" in decoded else "\n"
                charset = "utf8mb4" if encoding.startswith("utf-8") else "cp1250"
                with path.open("r", encoding=encoding, newline="") as source:
                    expected_rows = sum(
                        1 for _ in csv.reader(source, delimiter=delimiter)
                    ) - 1
                return delimiter, line_terminator, charset, expected_rows

    raise ValueError(
        f"Header/delimiter mismatch in {path.name}. "
        f"Expected: {', '.join(expected_header)}"
    )


def main() -> None:
    files = {}
    for table, header in TABLES.items():
        path = RAW_DIR / f"{table}.csv"
        if not path.is_file():
            raise FileNotFoundError(f"Missing source file: {path}")
        delimiter, line_terminator, charset, expected_rows = inspect_csv(path, header)
        files[table] = (path, delimiter, line_terminator, charset, expected_rows)
        print(
            f"Validated {path.name}: delimiter={delimiter!r}, charset={charset}, "
            f"source_rows={expected_rows:,}"
        )

    password = getpass.getpass("MySQL password for user root: ")
    connection = mysql.connector.connect(
        host="localhost",
        port=3306,
        user="root",
        password=password,
        database="berka_bank_raw",
        allow_local_infile=True,
    )

    try:
        cursor = connection.cursor()
        tick = chr(96)

        # Reload from the current source files on every run.
        for table in TABLES:
            cursor.execute(f"TRUNCATE TABLE {tick}{table}{tick}")

        for table, header in TABLES.items():
            path, delimiter, line_terminator, charset, expected_rows = files[table]
            quoted_table = f"{tick}{table}{tick}"
            columns = ", ".join(f"{tick}{column}{tick}" for column in header)

            escaped_path = path.resolve().as_posix().replace("'", "''")
            escaped_delimiter = delimiter.replace("'", "''")
            line_literal = r"\r\n" if line_terminator == "\r\n" else r"\n"
            statement = f"""
                LOAD DATA LOCAL INFILE '{escaped_path}'
                INTO TABLE {quoted_table}
                CHARACTER SET {charset}
                FIELDS TERMINATED BY '{escaped_delimiter}'
                OPTIONALLY ENCLOSED BY '"'
                LINES TERMINATED BY '{line_literal}'
                IGNORE 1 LINES
                ({columns})
            """
            cursor.execute(statement)

            cursor.execute("SHOW WARNINGS")
            warnings = cursor.fetchall()
            if warnings:
                print(f"Warnings for {table}:")
                for warning in warnings[:10]:
                    print(f"  {warning}")

            cursor.execute(f"SELECT COUNT(*) FROM {quoted_table}")
            actual_rows = cursor.fetchone()[0]
            print(
                f"Loaded berka_bank_raw.{table}: {actual_rows:,} rows "
                f"(expected {expected_rows:,})"
            )
            connection.commit()
            if actual_rows != expected_rows:
                raise RuntimeError(
                    f"Row-count mismatch for {table}: expected {expected_rows}, "
                    f"found {actual_rows}. Stop and inspect warnings above."
                )

        connection.commit()
        cursor.close()
        print("Raw ingestion completed with source/database row counts matching.")
    finally:
        connection.close()


if __name__ == "__main__":
    main()


