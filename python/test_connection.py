
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL
from getpass import getpass

# Database connection details
password = getpass("Enter your PostgreSQL password: ")

connection_url = URL.create(
    drivername="postgresql+psycopg2",
    username="postgres",
    password=password,
    host="localhost",
    port=5432,
    database="ecommerce_analytics"
)

try:
    engine = create_engine(connection_url)

    with engine.connect() as connection:
        result = connection.execute(
            text("""
                SELECT
                    version(),
                    current_database(),
                    current_user;
            """)
        )

        row = result.fetchone()

        print("\nConnection successful!")
        print("PostgreSQL Version:", row[0])
        print("Database:", row[1])
        print("User:", row[2])

    engine.dispose()

except Exception as e:
    print("\nConnection failed!")
    print("Error:", e)
