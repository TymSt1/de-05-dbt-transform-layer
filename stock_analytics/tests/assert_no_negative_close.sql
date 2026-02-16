-- Singular test: no stock should ever have a negative closing price
-- Returns any rows where close < 0 (should return 0 rows)

select
    date,
    symbol,
    close
from {{ ref('fct_daily_metrics') }}
where close < 0