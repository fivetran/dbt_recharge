
with base as (

    select *
    from {{ ref('stg_recharge__charge_order_attribute_tmp') }}
),

fields as (

    select
        {{
            fivetran_utils.fill_staging_columns(
                source_columns = adapter.get_columns_in_relation(ref('stg_recharge__charge_order_attribute_tmp')),
                staging_columns = get_charge_order_attribute_columns()
            )
        }}
        {{ fivetran_utils.apply_source_relation(package_name='recharge') }}
    from base
),

final as (

    select
        source_relation,
        charge_id,
        index,
        order_attribute, -- [DEPRECATED] use name and value instead
        name,
        value
    from fields
)

select *
from final