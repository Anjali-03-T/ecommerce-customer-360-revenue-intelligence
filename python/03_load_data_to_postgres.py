
import pandas as pd
from pathlib import Path
from sqlalchemy import create_engine, URL, text
from getpass import getpass

# Database connection
password = getpass("Enter PostgreSQL password: ")

connection_url = URL.create(
    drivername="postgresql+psycopg2",
    username="postgres",
    password=password,
    host="localhost",
    port=5432,
    database="ecommerce_analytics"
)

engine = create_engine(connection_url)

# Processed data folder
DATA_DIR = Path("data/processed")

# Nine datasets
files = [
    "customers",
    "geolocation",
    "order_items",
    "payments",
    "reviews",
    "orders",
    "products",
    "sellers",
    "category_translation"
]

# Date columns to parse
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

try:
    for name in files:
        print(f"\nLoading {name}...")

        parse_dates = date_columns.get(name, [])

        df = pd.read_csv(
            DATA_DIR / f"{name}.csv",
            parse_dates=parse_dates
        )

        df.to_sql(
            name=name,
            con=engine,
            if_exists="replace",
            index=False,
            chunksize=5000
        )

        print(f"Successfully loaded {len(df):,} rows.")

    print("\nAll datasets loaded successfully!")

    # Verify database tables
    with engine.connect() as connection:
        for name in files:
            count = connection.execute(
                text(f'SELECT COUNT(*) FROM "{name}"')
            ).scalar_one()

            print(f"{name}: {count:,} rows in PostgreSQL")

except Exception as e:
    print("\nData loading failed!")
    print("Error:", e)

finally:
    engine.dispose()
