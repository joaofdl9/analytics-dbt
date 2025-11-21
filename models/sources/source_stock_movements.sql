{{ config(materialized='view') }}

SELECT
    company_id,
    product_id,
    derivative_id,
    department_id,
    movement_date,
    warehouse_id,
    transaction_type,
    stock_status,
    is_outbound,
    quantity,
    amount,
    previous_quantity,
    current_quantity,
    current_value,
    requester_id,
    cost_center_id,
    receiver_id,
    project_number,
    requisition_number,
    requisition_sequence,
    branch_id,
    supplier_id,
    last_modified,
    movement_sequence,
    document_number,
    load_date

FROM {{ source('raw_data', 'raw_stock_movements') }}
