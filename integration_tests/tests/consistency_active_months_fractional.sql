-- Fails when active_months / active_months_to_date are computed with integer division
-- (datediff / 30) instead of fractional months (datediff / 30.0), as seen on Postgres and Redshift.
-- Returns offending rows; the test passes when none are returned.

with details as (
    select
        'customer_details' as model,
        cast(customer_id as {{ dbt.type_string() }}) as customer_id,
        active_months as actual,
        round(cast({{ dbt.datediff("first_charge_processed_at", dbt.current_timestamp_backcompat(), "day") }} * 1.0 / 30
            as {{ dbt.type_numeric() }}), 2) as expected
    from {{ ref('recharge__customer_details') }}
    where first_charge_processed_at is not null
),

daily_rollup as (
    select
        'customer_daily_rollup' as model,
        cast(r.customer_id as {{ dbt.type_string() }}) as customer_id,
        r.active_months_to_date as actual,
        round(cast({{ dbt.datediff("d.first_charge_processed_at", "r.date_day", "day") }} * 1.0 / 30
            as {{ dbt.type_numeric() }}), 2) as expected
    from {{ ref('recharge__customer_daily_rollup') }} as r
    join {{ ref('recharge__customer_details') }} as d
        on r.customer_id = d.customer_id
        and r.source_relation = d.source_relation
    where d.first_charge_processed_at is not null
),

unioned as (
    select * from details
    union all
    select * from daily_rollup
)

select *
from unioned
where abs(actual - expected) > 0.01
