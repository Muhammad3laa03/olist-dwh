"""Load the Olist CSVs into the raw schema, exactly as they are."""
import glob
import os
import re

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()

db_url = os.getenv("DATABASE_URL")
if not db_url:
    raise SystemExit("DATABASE_URL is missing from .env")

engine = create_engine(db_url)

files = sorted(glob.glob("data/*.csv"))
if not files:
    raise SystemExit("No CSV files found in data/")


def clean(name: str) -> str:
    name = re.sub(r"[^0-9a-zA-Z_]", "_", name).strip("_").lower()
    return re.sub(r"_+", "_", name)


with engine.begin() as conn:
    conn.execute(text("CREATE SCHEMA IF NOT EXISTS raw"))

total = 0
for path in files:
    table = clean(os.path.splitext(os.path.basename(path))[0])
    df = pd.read_csv(path)
    df.columns = [clean(c) for c in df.columns]
    df.to_sql(table, engine, schema="raw", if_exists="replace", index=False, chunksize=5000)
    total += len(df)
    print(f"{table:45s} {len(df):>9,} rows")

print(f"{'TOTAL':45s} {total:>9,} rows")
