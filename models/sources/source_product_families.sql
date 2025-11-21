{{ config(materialized='view') }}

SELECT
    company_id,
    family_id,
    family_name

FROM {{ source('raw_data', 'raw_product_families') }}
