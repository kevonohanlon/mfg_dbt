with source as (

    select * from {{ source('erp', 'plants') }}

),

renamed as (

    select
        plant_id,
        plant_name,
        city,
        state_province,
        country                    as country_code,
        plant_type,
        plant_manager,
        updated_at::timestamp_ntz  as source_updated_at,
        _loaded_at                 as loaded_at,
        _source                    as source_system
    from source

)

select * from renamed