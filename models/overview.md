{% docs __overview__ %}

# Manufacturing shipments: dbt + Snowflake star schema

This site documents a dbt Core project that turns raw ERP, TMS and MES extracts from a
three-plant manufacturer into a tested Kimball star schema on Snowflake.
It was built by **Kevon O'Hanlon** as a hands-on portfolio project.
Source code: [github.com/kevonohanlon/mfg_dbt](https://github.com/kevonohanlon/mfg_dbt)

## The business question

*What is our on-time delivery rate by plant, and who was running each plant at the time?*

## Architecture

| Layer | Snowflake schema | What happens there |
|---|---|---|
| Bronze | `RAW` | Files and extracts land as-is (SAP plant master, TMS shipments, MES downtime) |
| Silver | `STAGING` | `stg_` views: renamed, typed, shipments deduplicated from an append-only feed |
| History | `SNAPSHOTS` | `snp_erp__plants`: SCD Type 2 history of the plant master |
| Gold | `ANALYTICS` | `dim_plant` (one row per plant version) and `fct_shipments` (one row per shipment, incremental MERGE) |

## Data quality

16 automated tests run on every build: unique and not-null keys, accepted values for
status and transport mode, and foreign-key relationships that Snowflake does not enforce.
`dbt build` stops downstream models when a test fails, so bad data never reaches the reporting layer.

## How to explore this site

- **Lineage graph:** click the blue button at the bottom right. Start at `fct_shipments` and follow it upstream.
- **Model pages:** in the left panel, open **Projects > mfg_dbt > models > marts** to see column definitions, tests and the SQL for each table.
- **Sources:** open **Sources** to see the raw tables and their freshness rules.

{% enddocs %}