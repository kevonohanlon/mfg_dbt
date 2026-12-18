{{
    config(
        materialized = 'incremental',
        unique_key = 'shipment_id',
        incremental_strategy = 'merge',
        on_schema_change = 'append_new_columns'
    )
}}

with shipments as (

    select * from {{ ref('stg_tms__plant_shipments') }}

    {% if is_incremental() %}
    -- Only on incremental runs: rows changed since the last load
    where source_updated_at > (select max(source_updated_at) from {{ this }})
    {% endif %}

),

plants as (

    select * from {{ ref('dim_plant') }}

),

final as (

    select
        -- keys
        s.shipment_id,
        coalesce(p.plant_sk, '-1')          as plant_sk,
        s.ship_date,
        s.customer_id,
        s.carrier_scac,

        -- descriptive (degenerate dimensions)
        s.transport_mode,
        s.shipment_status,
        s.planned_delivery_date,
        s.actual_delivery_date,

        -- measures
        s.pallets,
        s.gross_weight_lb,
        s.freight_cost_usd,
        s.transit_days,
        s.is_on_time,

        -- audit
        s.source_updated_at,
        current_timestamp()                 as dbt_loaded_at

    from shipments s
    left join plants p
        on  s.plant_id = p.plant_id
        and s.ship_date::timestamp_ntz >= p.valid_from
        and s.ship_date::timestamp_ntz <  p.valid_to

)

select * from final