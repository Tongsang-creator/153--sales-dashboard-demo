"""Load Olist Brazilian E-commerce CSVs into SQLite.

Usage:
    python load_to_sqlite.py

Reads from ./data/*.csv, writes to ./olist.db
"""

import sqlite3
import sys
from pathlib import Path

import pandas as pd

DATA_DIR = Path(__file__).parent / "data"
DB_PATH = Path(__file__).parent / "olist.db"

TABLES = {
    "customers": "olist_customers_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}


def main() -> int:
    if not DATA_DIR.exists():
        print(f"ERROR: {DATA_DIR} not found. Download Olist dataset from Kaggle.")
        return 1

    if DB_PATH.exists():
        DB_PATH.unlink()
        print(f"Removed existing {DB_PATH.name}")

    conn = sqlite3.connect(DB_PATH)
    try:
        for table, filename in TABLES.items():
            csv_path = DATA_DIR / filename
            if not csv_path.exists():
                print(f"SKIP {table}: {filename} not found")
                continue

            df = pd.read_csv(csv_path)
            df.to_sql(table, conn, if_exists="replace", index=False)
            print(f"OK   {table:25s} {len(df):>8,} rows")

        cur = conn.cursor()
        cur.execute("CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id)")
        cur.execute("CREATE INDEX IF NOT EXISTS idx_items_order ON order_items(order_id)")
        cur.execute("CREATE INDEX IF NOT EXISTS idx_items_product ON order_items(product_id)")
        cur.execute("CREATE INDEX IF NOT EXISTS idx_reviews_order ON order_reviews(order_id)")
        conn.commit()
        print("Indexes created.")

    finally:
        conn.close()

    print(f"\nDone. DB: {DB_PATH}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
