-- Intermediate: daily returns and moving averages per stock
-- Builds on staged prices, adds computed financial metrics

with prices as (
    select * from {{ ref('stg_stock_prices') }}
),

with_returns as (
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

        -- Daily return: (today's close - yesterday's close) / yesterday's close
        round(
            (close - lag(close) over (partition by symbol order by date))
            / nullif(lag(close) over (partition by symbol order by date), 0) * 100,
            4
        ) as daily_return_pct,

        -- Moving averages
        round(avg(close) over (
            partition by symbol order by date
            rows between 6 preceding and current row
        ), 2) as ma_7,

        round(avg(close) over (
            partition by symbol order by date
            rows between 29 preceding and current row
        ), 2) as ma_30,

        round(avg(close) over (
            partition by symbol order by date
            rows between 89 preceding and current row
        ), 2) as ma_90,

        -- Volume moving average
        round(avg(volume) over (
            partition by symbol order by date
            rows between 29 preceding and current row
        )) as volume_ma_30

    from prices
)

select * from with_returns