{{ config(materialized='view') }}

SELECT
    user_id,
    full_name

FROM {{ source('raw_data', 'raw_users') }}
