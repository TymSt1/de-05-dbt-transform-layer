-- Staging: clean and type-cast raw stock metadata
-- Deduplicates by symbol, keeps most recent load

with source as (
    select * from {{ source('raw', 'stock_metadata') }}
),

cast_types as (
    select
        trim(symbol)                                    as symbol,
        trim(name)                                      as name,
        trim(sector)                                    as sector,
        nullif(trim(market_cap_billions), '')::numeric(10,1)  as market_cap_billions,
        coalesce(nullif(trim(currency), ''), 'USD')     as currency,
        loaded_at
    from source
    where trim(symbol) != ''
),

deduplicated as (
    select
        *,
        row_number() over (
            partition by symbol
            order by loaded_at desc
        ) as row_num
    from cast_types
)

select
    symbol,
    name,
    sector,
    market_cap_billions,
    currency,
    loaded_at
from deduplicated
where row_num = 1