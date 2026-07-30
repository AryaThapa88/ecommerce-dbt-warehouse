{% macro generate_date_spine(start_date, end_date) %}
/*
  Generates a complete date spine between start_date and end_date.
  Wraps dbt_date.get_date_dimension for a consistent interface.

  Usage:
    {{ generate_date_spine("'2022-01-01'", "current_date()") }}
*/
{{ dbt_date.get_date_dimension(start_date, end_date) }}
{% endmacro %}
