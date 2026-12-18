with source as (

    select * from {{ source('tms', 'plant_shipments') }}

),

latest as (

    -- QUALIFY = filter on a window function without a wrapping CTE.
    -- T-SQL equivalent: ROW_NUMBER() in a CTE, then WHERE rn = 1
    select *
    from source
    qualify row_number() over (
        partition by shipment_id
        order by updated_at desc, _loaded_at desc
    ) = 1

),

renamed as (

    select
        shipment_id,
        origin_plant_id                  as plant_id,
        customer_id,
        carrier_scac,
        dest_city,
        dest_state,
        upper(mode)                      as transport_mode,
        upper(shipment_status)           as shipment_status,
        ship_date,
        planned_delivery                 as planned_delivery_date,
        actual_delivery                  as actual_delivery_date,
        pallets,
        gross_weight_lb,
        freight_cost_usd,
        case
            when actual_delivery is null then null
            else actual_delivery <= planned_delivery
        end                              as is_on_time,
        datediff('day', ship_date, actual_delivery) as transit_days,
        updated_at::timestamp_ntz        as source_updated_at,
        _loaded_at                       as loaded_at,
        _file_name                       as source_file_name
    from latest

)

select * from renamed