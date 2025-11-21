{{ config(materialized='view') }}

SELECT
    company_id,
    requisition_number,
    requisition_sequence,
    product_id,
    requested_quantity

FROM {{ source('raw_data', 'raw_stock_requisitions') }}
