-- Staging: clean and type-cast raw stock prices
-- Deduplicates by (date, symbol), drops rows with null close prices

with source as (
    select * from {{ source('raw', 'stock_prices') }}
),

cast_types as (
    select
        date::date                          as date,
        trim(symbol)                        as symbol,
        trim(name)                          as name,
        trim(sector)                        as sector,
        nullif(trim(open), '')::numeric(12,2)   as open,
        nullif(trim(high), '')::numeric(12,2)   as high,
        nullif(trim(low), '')::numeric(12,2)    as low,
        nullif(trim(close), '')::numeric(12,2)  as close,
        nullif(trim(volume), '')::bigint        as volume,
        loaded_at
    from source
    where
        date is not null
        and trim(symbol) != ''
),

deduplicated as (
    select
        *,
        row_number() over (
            partition by date, symbol
            order by loaded_at desc
        ) as row_num
    from cast_types
)

select
    date,
    symbol,
    name,
    sector,
    open,
    high,
    low,
    close,
    volume,
    loaded_at
from deduplicated
where row_num = 1
  and close is not null