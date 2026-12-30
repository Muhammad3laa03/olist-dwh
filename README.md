# Olist Data Warehouse

An end-to-end data warehouse on the [Olist Brazilian e-commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): nine raw CSVs loaded into PostgreSQL as-is, cleaned through a dbt staging layer, modelled into a star schema of dimensions and facts, tested, and topped with an analytical mart for revenue.

The point of the project is the modelling, not the dashboard. Analysis never reads the raw files: it reads the fact and dimension tables, which are tested and documented.

## Architecture

```
CSV files  ->  raw schema      loaded as-is, no logic
           ->  staging models  clean, cast, rename
           ->  dim_* / fct_*   star schema
           ->  mart_*          analysis
```

## Stack

| Layer | Tool |
|---|---|
| Storage | PostgreSQL 18 |
| Transform | dbt-core 1.13 with dbt-postgres 1.11 |
| Load | Python 3.14, pandas, SQLAlchemy, psycopg2 |

## Repository layout

```
olist-dwh/
├── load_raw.py          # reads every CSV in data/ into the raw schema
├── .env                 # DATABASE_URL (not committed)
├── .gitignore
└── olist_dbt/           # the dbt project
    └── models/
        ├── staging/     # 8 models, one per source table
        └── marts/       # dimensions, facts and the revenue mart
```

## How to run

```bash
# 1. credentials
cp .env.example .env      # then put your own password in it

# 2. load the raw data (download the 9 CSVs into data/ first)
python load_raw.py

# 3. build and test the warehouse
cd olist_dbt
dbt run
dbt test
```

`dbt docs generate && dbt docs serve` opens the documentation site with the lineage graph.

## The star schema

| Model | Grain | What it holds |
|---|---|---|
| `dim_dates` | one row per day | year, month, quarter, day of week, month start |
| `dim_customers` | one row per customer | city, state, zip prefix |
| `dim_products` | one row per product | category in Portuguese and English, weight and dimensions |
| `dim_sellers` | one row per seller | city, state |
| `fct_orders` | one row per order | status, purchase and delivery timestamps, `is_delivered`, `is_late` |
| `fct_order_items` | one row per order line | price, freight, `item_total` |
| `mart_monthly_revenue` | one row per month and category | orders, items, revenue |

`dim_dates` is generated from a date spine rather than derived from the orders, so days with no sales still exist and month-on-month comparisons do not silently skip gaps.

## Data

Source: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), CC BY-NC-SA 4.0. The raw files are not committed.

| Table | Rows |
|---|---|
| customers | 99,441 |
| geolocation | 1,000,163 |
| order_items | 112,650 |
| payments | 103,886 |
| reviews | 99,224 |
| orders | 99,441 |
| products | 32,951 |
| sellers | 3,095 |
| category translation | 71 |
| **total** | **1,550,922** |

## What the data says

Across the 98,199 orders that were not cancelled or unavailable, the warehouse holds **R$15,735,527** of revenue over 112,101 items, between September 2016 and September 2018.

- `health_beauty` is the largest category by revenue, followed by `watches_gifts`, `computers_accessories` and `bed_bath_table`.
- The strongest single month for a category is `health_beauty` in August 2018: R$136,823 across 772 orders.
- Revenue is price plus freight. It is gross of refunds and does not deduct payment fees.

## Tests

17 data tests run on every build:

- `unique` and `not_null` on every primary key.
- `accepted_values` on `order_status`, so an unexpected status fails the build instead of quietly changing a total.
- `relationships` from each fact to its dimensions, which is what makes the star schema real: every key in a fact table must exist in the dimension it points to.

Row counts are also checked against the source: `fct_orders` holds exactly 99,441 rows, the same as the raw orders table, so the joins neither lose nor duplicate rows.

## Limits

- 1,242 orders are excluded as cancelled or unavailable. Revenue figures exclude them by design.
- 2016 is thin: the marketplace ramps up through 2017, so early months are not comparable to later ones.
- The geolocation table is loaded but not yet modelled; a `dim_geolocation` keyed on zip prefix would let revenue be mapped geographically.
- Payment values live in their own table and are not yet joined to the facts, so revenue here is item value, not collected cash.

## Next

- A Streamlit dashboard reading `mart_monthly_revenue`.
- A `dim_geolocation` and a delivery-performance mart.
- Orchestration so the pipeline refreshes on a schedule.
