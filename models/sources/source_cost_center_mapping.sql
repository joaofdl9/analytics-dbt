{{ config(materialized='view') }}

SELECT
    cost_center_id,
    cost_center_family_id,
    new_cost_center_id,
    cost_center_family_name,
    new_cost_center_name

FROM {{ source('raw_data', 'raw_cost_center_mapping') }}
