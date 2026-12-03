"""Build the SQLite database used by the e-commerce SQL case study."""

from __future__ import annotations

import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
DB_PATH = ROOT / "data" / "olist.sqlite"

DATE_COLUMNS = {
    "orders": [
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ],
    "order_items": ["shipping_limit_date"],
    "order_reviews": ["review_creation_date", "review_answer_timestamp"],
}


def read_csv(name: str, **kwargs) -> pd.DataFrame:
    return pd.read_csv(RAW / name, **kwargs)


def load_tables(conn: sqlite3.Connection) -> dict[str, int]:
    tables: dict[str, pd.DataFrame] = {}

    tables["customers"] = read_csv(
        "olist_customers_dataset.csv",
        dtype={
            "customer_id": "string",
            "customer_unique_id": "string",
            "customer_zip_code_prefix": "string",
            "customer_city": "string",
            "customer_state": "string",
        },
    )

    tables["geolocation"] = read_csv(
        "olist_geolocation_dataset.csv",
        dtype={
            "geolocation_zip_code_prefix": "string",
            "geolocation_city": "string",
            "geolocation_state": "string",
        },
    )

    tables["orders"] = read_csv(
        "olist_orders_dataset.csv",
        dtype={
            "order_id": "string",
            "customer_id": "string",
            "order_status": "string",
        },
        parse_dates=DATE_COLUMNS["orders"],
    )

    tables["order_items"] = read_csv(
        "olist_order_items_dataset.csv",
        dtype={
            "order_id": "string",
            "product_id": "string",
            "seller_id": "string",
        },
        parse_dates=DATE_COLUMNS["order_items"],
    )

    tables["order_payments"] = read_csv(
        "olist_order_payments_dataset.csv",
        dtype={"order_id": "string", "payment_type": "string"},
    )

    tables["order_reviews"] = read_csv(
        "olist_order_reviews_dataset.csv",
        dtype={
            "review_id": "string",
            "order_id": "string",
            "review_comment_title": "string",
            "review_comment_message": "string",
        },
        parse_dates=DATE_COLUMNS["order_reviews"],
    )

    tables["products"] = read_csv(
        "olist_products_dataset.csv",
        dtype={
            "product_id": "string",
            "product_category_name": "string",
        },
    )

    tables["sellers"] = read_csv(
        "olist_sellers_dataset.csv",
        dtype={
            "seller_id": "string",
            "seller_zip_code_prefix": "string",
            "seller_city": "string",
            "seller_state": "string",
        },
    )

    tables["product_category_translation"] = read_csv(
        "product_category_name_translation.csv",
        dtype={
            "product_category_name": "string",
            "product_category_name_english": "string",
        },
    )

    counts: dict[str, int] = {}
    for name, frame in tables.items():
        frame.to_sql(name, conn, if_exists="replace", index=False, chunksize=10_000)
        counts[name] = len(frame)
    return counts


def create_indexes(conn: sqlite3.Connection) -> None:
    statements = [
        "CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id)",
        "CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(order_status)",
        "CREATE INDEX IF NOT EXISTS idx_orders_purchase ON orders(order_purchase_timestamp)",
        "CREATE INDEX IF NOT EXISTS idx_orders_delivered ON orders(order_delivered_customer_date)",
        "CREATE INDEX IF NOT EXISTS idx_items_order ON order_items(order_id)",
        "CREATE INDEX IF NOT EXISTS idx_items_product ON order_items(product_id)",
        "CREATE INDEX IF NOT EXISTS idx_items_seller ON order_items(seller_id)",
        "CREATE INDEX IF NOT EXISTS idx_payments_order ON order_payments(order_id)",
        "CREATE INDEX IF NOT EXISTS idx_reviews_order ON order_reviews(order_id)",
        "CREATE INDEX IF NOT EXISTS idx_customers_unique ON customers(customer_unique_id)",
        "CREATE INDEX IF NOT EXISTS idx_customers_state ON customers(customer_state)",
        "CREATE INDEX IF NOT EXISTS idx_products_category ON products(product_category_name)",
        "CREATE INDEX IF NOT EXISTS idx_sellers_state ON sellers(seller_state)",
        "CREATE INDEX IF NOT EXISTS idx_geo_zip ON geolocation(geolocation_zip_code_prefix)",
    ]
    for statement in statements:
        conn.execute(statement)


def main() -> int:
    if not RAW.exists():
        raise SystemExit(f"Raw data directory not found: {RAW}")

    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    if DB_PATH.exists():
        DB_PATH.unlink()

    with sqlite3.connect(DB_PATH) as conn:
        counts = load_tables(conn)
        create_indexes(conn)
        conn.commit()
        conn.execute("VACUUM")

    print(f"Built {DB_PATH}")
    for name, count in counts.items():
        print(f"  {name:<30} {count:>10,} rows")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
