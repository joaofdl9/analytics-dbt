{{ config(materialized='view') }}

SELECT
    company_id,
    product_id,
    family_id,
    product_name,
    origin_code,
    unit_of_measure

FROM {{ source('raw_data', 'raw_products') }}
