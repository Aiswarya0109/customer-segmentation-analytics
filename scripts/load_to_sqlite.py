"""Load Online Retail II (both sheets) into a SQLite database."""
import sqlite3
import pandas as pd

EXCEL_PATH = "data/online_retail_II.xlsx"
DB_PATH = "data/retail.db"

print("Reading Excel (this takes 2-3 minutes)...")
sheets = pd.read_excel(EXCEL_PATH, sheet_name=None, dtype={"Invoice": str, "StockCode": str})
df = pd.concat(sheets.values(), ignore_index=True)

# Clean column names: "Customer ID" -> customer_id
df.columns = ["invoice", "stock_code", "description", "quantity",
              "invoice_date", "price", "customer_id", "country"]
df["invoice_date"] = df["invoice_date"].astype(str)
df["customer_id"] = df["customer_id"].astype("Int64")

with sqlite3.connect(DB_PATH) as conn:
    df.to_sql("raw_transactions", conn, if_exists="replace", index=False)

print(f"Loaded {len(df):,} rows into {DB_PATH}, table raw_transactions")
