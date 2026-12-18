
import pandas as pd
from pathlib import Path

RAW_DIR = Path("data/raw")
PROCESSED_DIR = Path("data/processed")

PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

files = {
    "customers": "olist_customers_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "payments": "olist_order_payments_dataset.csv",
    "reviews": "olist_order_reviews_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv"
}

datasets = {}

# Load all datasets
for name, filename in files.items():
    datasets[name] = pd.read_csv(RAW_DIR / filename)

print("Starting data cleaning...")

# 1. Remove exact duplicate geolocation rows
datasets["geolocation"] = (
    datasets["geolocation"].drop_duplicates().copy()
)

# 2. Handle missing product categories
datasets["products"]["product_category_name"] = (
    datasets["products"]["product_category_name"]
    .fillna("unknown")
)

# 3. Convert date columns to datetime
date_columns = {
    "orders": [
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date"
    ],
    "order_items": ["shipping_limit_date"],
    "reviews": [
        "review_creation_date",
        "review_answer_timestamp"
    ]
}

for dataset_name, columns in date_columns.items():
    for column in columns:
        datasets[dataset_name][column] = pd.to_datetime(
            datasets[dataset_name][column],
            errors="coerce"
        )

# 4. Preserve missing review comments
# No deletion or artificial text replacement.

# 5. Save processed datasets
for name, df in datasets.items():
    output_file = PROCESSED_DIR / f"{name}.csv"
    df.to_csv(output_file, index=False)

    print(
        f"{name}: {len(df):,} rows saved | "
        f"{df.shape[1]} columns"
    )

print("\nData cleaning completed successfully!")
print("Processed files saved in:", PROCESSED_DIR)
