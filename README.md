# Manufacturing shipments: dbt + Snowflake star schema

A hands-on dbt Core project on Snowflake for a multi-plant manufacturer
(SAP ERP, TMS and MES sources), built Bronze → Silver → Gold.

**[Browse the docs site and lineage graph](https://kevonohanlon.github.io/mfg_dbt/)**

## What's in it
- **Sources:** ERP plants, TMS shipments, MES downtime, with freshness SLAs
- **Staging (views):** renamed/typed models; shipments deduped from an append-only feed with `QUALIFY`
- **Snapshot:** SCD Type 2 history of the plant master
- **dim_plant:** hash surrogate keys, `is_current` flag, unknown member
- **fct_shipments:** incremental accumulating-snapshot fact (MERGE), point-in-time join to the plant version valid on the ship date
- **16 data tests:** unique, not_null, accepted_values, relationships; `dbt build` gates each layer on its tests

## Stack
dbt Core 1.12 · dbt-snowflake · Snowflake (key-pair service user, least-privilege role) · dbt_utils