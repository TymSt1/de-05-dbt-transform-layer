-- Intermediate: stock prices enriched with company metadata
-- Joins staged prices with staged metadata for downstream analysis

with prices as (
    select * from {{ ref('stg_stock_prices') }}
),

metadata as (
    select * from {{ ref('stg_stock_metadata') }}
),

enriched as (
    select
        p.date,
        p.symbol,
        p.name,
        p.sector,
        p.open,
        p.high,
        p.low,
        p.close,
        p.volume,
        m.market_cap_billions,
        m.currency
    from prices p
    left join metadata m
        on p.symbol = m.symbol
)

select * from enriched