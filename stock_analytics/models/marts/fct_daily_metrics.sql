-- Mart: daily stock metrics with returns, moving averages, and volatility
-- This is the primary table analysts and dashboards query

with daily_returns as (
    select * from {{ ref('int_daily_returns') }}
),

with_volatility as (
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
        daily_return_pct,
        ma_7,
        ma_30,
        ma_90,
        volume_ma_30,

        -- 30-day rolling volatility using our macro
        {{ calculate_volatility('daily_return_pct', 30, 'symbol', 'date') }}
            as volatility_30d,

        -- Volume ratio: today's volume vs 30-day average
        {{ safe_divide('volume', 'volume_ma_30', 2) }}
            as volume_ratio,

        -- Price position: where close sits between day's low and high
        {{ safe_divide('close - low', 'high - low', 4) }}
            as daily_price_position

    from daily_returns
)

select * from with_volatility