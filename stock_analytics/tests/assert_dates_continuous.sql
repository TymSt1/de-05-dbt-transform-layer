-- Singular test: check for unexpected gaps in trading dates per stock
-- A gap > 4 days likely means missing data (weekends = 2 days, long weekend = 3)
-- Returns any (symbol, date) pairs with suspiciously large gaps

with date_gaps as (
    select
        symbol,
        date,
        lag(date) over (partition by symbol order by date) as prev_date,
        date - lag(date) over (partition by symbol order by date) as days_gap
    from {{ ref('fct_daily_metrics') }}
)

select
    symbol,
    prev_date,
    date,
    days_gap
from date_gaps
where days_gap > 4