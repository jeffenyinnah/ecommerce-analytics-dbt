{% macro calculate_percentage(numerator, denominator, decimal_places=2) %}
    ROUND(
        100.0 * {{ numerator }} / NULLIF({{ denominator }}, 0), {{ decimal_places }}
    )

{% endmacro %}