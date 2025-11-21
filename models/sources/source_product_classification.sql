{{ config(materialized='view') }}

SELECT
    product_id,
    product_description,
    safety_group,
    safety_responsible

FROM {{ source('raw_data', 'raw_product_classification') }}
