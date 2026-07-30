{% macro safe_divide(numerator, denominator) %}
/*
  Cross-database safe division macro (returns NULL instead of divide-by-zero).

  Usage: {{ safe_divide('net_revenue', 'order_count') }}
*/
{% if target.type == 'bigquery' %}
    safe_divide({{ numerator }}, nullif({{ denominator }}, 0))
{% else %}
    case when {{ denominator }} = 0 then null
         else {{ numerator }}::float / {{ denominator }}
    end
{% endif %}
{% endmacro %}
