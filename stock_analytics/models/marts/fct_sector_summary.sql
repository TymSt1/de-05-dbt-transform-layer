-- Mart: daily sector-level summary with best/worst performers
-- Aggregates from the daily metrics fact table

with daily_metrics as (
    select * from {{ ref('fct_daily_metrics') }}
),

sector_agg as (
    select
        date,
        sector,
        count(*)                                as stock_count,
        round(avg(daily_return_pct), 4)         as avg_daily_return_pct,
        round(avg(volatility_30d), 4)           as avg_volatility_30d,
        sum(volume)                             as total_volume,
        round(avg(close), 2)                    as avg_close_price
    from daily_metrics
    group by date, sector
),

best_worst as (
    select
        date,
        sector,
        -- Best performer: highest return that day
        (array_agg(symbol order by daily_return_pct desc nulls last))[1]
            as best_performer,
        round(max(daily_return_pct), 4)
            as best_return_pct,
        -- Worst performer: lowest return that day
        (array_agg(symbol order by daily_return_pct asc nulls last))[1]
            as worst_performer,
        round(min(daily_return_pct), 4)
            as worst_return_pct
    from daily_metrics
    where daily_return_pct is not null
    group by date, sector
)

select
    sa.date,
    sa.sector,
    sa.stock_count,
    sa.avg_daily_return_pct,
    sa.avg_volatility_30d,
    sa.total_volume,
    sa.avg_close_price,
    bw.best_performer,
    bw.best_return_pct,
    bw.worst_performer,
    bw.worst_return_pct
from sector_agg sa
left join best_worst bw
    on sa.date = bw.date
    and sa.sector = bw.sector