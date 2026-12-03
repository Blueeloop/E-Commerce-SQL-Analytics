"""Download the Olist Brazilian e-commerce CSVs from Kaggle."""

from __future__ import annotations

import sys
import urllib.request
import zipfile
from pathlib import Path

DATASET_URL = "https://www.kaggle.com/api/v1/datasets/download/olistbr/brazilian-ecommerce"
EXPECTED_FILES = [
    "olist_customers_dataset.csv",
    "olist_geolocation_dataset.csv",
    "olist_order_items_dataset.csv",
    "olist_order_payments_dataset.csv",
    "olist_order_reviews_dataset.csv",
    "olist_orders_dataset.csv",
    "olist_products_dataset.csv",
    "olist_sellers_dataset.csv",
    "product_category_name_translation.csv",
]


def main() -> int:
    root = Path(__file__).resolve().parents[1]
    raw_dir = root / "data" / "raw"
    raw_dir.mkdir(parents=True, exist_ok=True)

    missing = [name for name in EXPECTED_FILES if not (raw_dir / name).exists()]
    if not missing:
        print(f"Raw data already present in {raw_dir}")
        return 0

    archive = raw_dir / "olist.zip"
    print(f"Downloading {DATASET_URL}")
    urllib.request.urlretrieve(DATASET_URL, archive)
    print(f"Saved {archive.stat().st_size / 1_000_000:.1f} MB to {archive}")

    with zipfile.ZipFile(archive) as zf:
        zf.extractall(raw_dir)

    missing = [name for name in EXPECTED_FILES if not (raw_dir / name).exists()]
    if missing:
        print("Download incomplete; missing: " + ", ".join(missing), file=sys.stderr)
        return 1

    print(f"Extracted {len(EXPECTED_FILES)} CSVs to {raw_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
