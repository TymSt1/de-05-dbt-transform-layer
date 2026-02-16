-- Calculates a moving average over a specified window
-- Usage: {{ calculate_moving_average('close', 30, 'symbol', 'date') }}

{% macro calculate_moving_average(column, window_size, partition_by, order_by) %}
    round(
        avg({{ column }}) over (
            partition by {{ partition_by }}
            order by {{ order_by }}
            rows between {{ window_size - 1 }} preceding and current row
        ), 2
    )
{% endmacro %}