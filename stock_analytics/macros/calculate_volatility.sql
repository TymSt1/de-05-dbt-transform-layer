-- Calculates rolling standard deviation (volatility) over a specified window
-- Usage: {{ calculate_volatility('daily_return_pct', 30, 'symbol', 'date') }}

{% macro calculate_volatility(column, window_size, partition_by, order_by) %}
    round(
        stddev({{ column }}) over (
            partition by {{ partition_by }}
            order by {{ order_by }}
            rows between {{ window_size - 1 }} preceding and current row
        ), 4
    )
{% endmacro %}