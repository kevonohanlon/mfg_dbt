with snapshot as (

    select * from {{ ref('snp_erp__plants') }}    -- ref() works for snapshots too

),

plant_versions as (

    select
        {{ dbt_utils.generate_surrogate_key(['plant_id', 'dbt_valid_from']) }} as plant_sk,
        plant_id,
        plant_name,
        city,
        state_province,
        country_code,
        plant_type,
        plant_manager,
        dbt_valid_from                                   as valid_from,
        dbt_valid_to                                     as valid_to,
        dbt_valid_to = to_timestamp_ntz('9999-12-31')    as is_current
    from snapshot

),

unknown_member as (

    select
        '-1'                                   as plant_sk,
        'UNKNOWN'                              as plant_id,
        'Unknown plant'                        as plant_name,
        null                                   as city,
        null                                   as state_province,
        null                                   as country_code,
        null                                   as plant_type,
        null                                   as plant_manager,
        to_timestamp_ntz('1900-01-01')         as valid_from,
        to_timestamp_ntz('9999-12-31')         as valid_to,
        true                                   as is_current

)

select * from plant_versions
union all
select * from unknown_member