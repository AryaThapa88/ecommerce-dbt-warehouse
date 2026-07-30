# E-Commerce dbt Data Warehouse

A production dbt project modelling an e-commerce data warehouse with a clean three-layer architecture. Supports BigQuery, Redshift, and Snowflake.

![dbt](https://img.shields.io/badge/dbt-1.8-orange?logo=dbt)
![BigQuery](https://img.shields.io/badge/BigQuery-supported-blue?logo=google-cloud)
![Redshift](https://img.shields.io/badge/Redshift-supported-red?logo=amazon-aws)
![CI](https://github.com/yourusername/ecommerce-dbt-warehouse/actions/workflows/ci.yml/badge.svg)

## Architecture

```
Sources (raw)
    └── Staging (views)         — rename, cast, filter; no business logic
            └── Intermediate (ephemeral) — joins, enrichment, pre-aggregation
                    └── Marts (tables)   — business-facing models
                            ├── core/
                            │   ├── fact_orders        (incremental, partitioned)
                            │   ├── dim_customers      (SCD Type 1 + lifetime metrics)
                            │   └── dim_products
                            └── marketing/
                                └── fct_revenue_by_segment
```

## Models

| Model | Materialization | Grain | Description |
|---|---|---|---|
| `stg_orders` | View | order_id | Cleaned raw orders |
| `stg_order_items` | View | order_item_id | Cleaned line items with gross/net amounts |
| `stg_customers` | View | customer_id | Cleaned customer master |
| `stg_products` | View | product_id | Cleaned product catalog |
| `int_order_items_enriched` | Ephemeral | order_item_id | Items joined with products; margin computed |
| `int_customer_orders_summary` | Ephemeral | customer_id | Per-customer lifetime metrics |
| `fact_orders` | Incremental table | order_id | Central order fact with revenue/margin metrics |
| `dim_customers` | Table | customer_id | Customer dimension with RFM segment |
| `dim_products` | Table | product_id | Product dimension with sales stats |
| `fct_revenue_by_segment` | Table | date × country × segment | Marketing revenue dashboard feed |

## Quick Start

```bash
git clone https://github.com/yourusername/ecommerce-dbt-warehouse.git
cd ecommerce-dbt-warehouse
pip install dbt-bigquery   # or dbt-redshift / dbt-snowflake
cp profiles.yml ~/.dbt/profiles.yml  # then fill in your connection

dbt deps          # install packages
dbt seed          # load reference data (country_codes)
dbt run           # build all models
dbt test          # run all tests
dbt docs generate && dbt docs serve   # browse lineage graph at localhost:8080
```

## Testing

Every model has schema tests. Key tests include:
- `unique` + `not_null` on all primary keys
- `accepted_values` on status and segment columns
- `relationships` ensuring referential integrity across models
- `dbt_utils.accepted_range` on numeric columns

```bash
dbt test                          # all tests
dbt test --select fact_orders     # single model
dbt test --select tag:critical    # tagged critical tests only
```

## License

MIT
