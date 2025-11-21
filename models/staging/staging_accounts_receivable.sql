{{ config(materialized='table') }}

/*
  Staging model for accounts receivable
  Consolidates receivable titles with payment movements

  Source tables referenced:
  - Receivable titles
  - Payment movements
  - Customers
  - Banks and portfolios
  - Sales invoices
*/

SELECT
  -- Placeholder: simplified demo model schema
  5001 AS customer_id,
  1 AS company_id,
  1 AS branch_id,
  'REC-2025-001' AS receivable_number,
  'INV' AS receivable_type_code,
  'O' AS receivable_status,
  CURRENT_DATE AS issue_date,
  CURRENT_DATE + INTERVAL '30 days' AS current_due_date,
  1000.00 AS open_amount,
  1000.00 AS original_amount,
  CURRENT_DATE AS load_date

LIMIT 0  -- Returns no rows, schema only
