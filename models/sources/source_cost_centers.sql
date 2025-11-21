{{ config(materialized='view') }}

SELECT
    company_id,
    cost_center_id,
    cost_center_name

FROM {{ source('raw_data', 'raw_cost_centers') }}
