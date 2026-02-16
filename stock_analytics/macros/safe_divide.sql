-- Safe division that returns NULL instead of dividing by zero
-- Usage: {{ safe_divide('revenue', 'units_sold') }}

{% macro safe_divide(numerator, denominator, decimals=4) %}
    round(
        {{ numerator }}::numeric / nullif({{ denominator }}::numeric, 0),
        {{ decimals }}
    )
{% endmacro %}