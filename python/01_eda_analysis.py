
import pandas as pd
from pathlib import Path

# Project data folder
DATA_DIR = Path("data/raw")

# All nine Olist datasets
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

# Load datasets
datasets = {}

for name, filename in files.items():
    file_path = DATA_DIR / filename
    datasets[name] = pd.read_csv(file_path)

print("\n========== DATASET OVERVIEW ==========\n")

for name, df in datasets.items():
    print(f"\nDataset: {name}")
    print("Rows:", df.shape[0])
    print("Columns:", df.shape[1])
    print("Column names:", list(df.columns))
    print("-" * 60)

print("\n========== DATA QUALITY REPORT ==========\n")

for name, df in datasets.items():

    print(f"\nDataset: {name}")

    # Count missing values
    missing = df.isnull().sum()
    missing = missing[missing > 0]

    if missing.empty:
        print("Missing values: None")
    else:
        print("Missing values:")
        print(missing.sort_values(ascending=False))

    # Count completely duplicated rows
    duplicate_count = df.duplicated().sum()
    print("Completely duplicated rows:", duplicate_count)

    # Check data types
    print("\nData types:")
    print(df.dtypes)

    print("-" * 60)

# Reload orders for focused investigation
orders = datasets["orders"].copy()

print("\n========== ORDER STATUS ANALYSIS ==========\n")

# Count orders by status
print("Orders by status:")
print(orders["order_status"].value_counts(dropna=False))

# Check missing delivery dates by order status
print("\nMissing delivery dates by order status:")

status_analysis = orders.groupby("order_status").agg(
    total_orders=("order_id", "count"),
    missing_delivery_dates=(
        "order_delivered_customer_date",
        lambda x: x.isna().sum()
    )
)

status_analysis["missing_percentage"] = (
    status_analysis["missing_delivery_dates"]
    / status_analysis["total_orders"] * 100
).round(2)

print(status_analysis)

# Investigate missing product categories
products = datasets["products"].copy()

print("\n========== PRODUCT CATEGORY ANALYSIS ==========\n")

print("Products without category:",
      products["product_category_name"].isna().sum())

print("Total products:", len(products))

# Investigate geolocation duplicates
geo = datasets["geolocation"].copy()

print("\n========== GEOLOCATION ANALYSIS ==========\n")

print("Total geolocation rows:", len(geo))
print("Exact duplicate rows:", geo.duplicated().sum())
print("Unique ZIP prefixes:",
      geo["geolocation_zip_code_prefix"].nunique())
