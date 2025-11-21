{{ config(materialized='table') }}

/*
  Staging model for budget entries
  Consolidates accounting journal entries with cost center and product classifications

  Source tables referenced:
  - Accounting ledger entries
  - Cost centers
  - Products and families
  - Stock movements
  - Users
  - Custom mappings
*/

SELECT
  -- Placeholder: this is a simplified demo model
  -- In production, this would contain the full transformation logic
  -- joining multiple source tables and applying business rules

  1 AS company_id,
  1 AS branch_id,
  '2024-001' AS entry_number,
  CURRENT_DATE AS entry_date,
  '41701' AS debit_account_code,
  'Raw Materials' AS debit_account_name,
  '11050' AS credit_account_code,
  'Cash' AS credit_account_name,
  201 AS cost_center_id,
  'Production Line 1' AS cost_center_name,
  1000.00 AS entry_amount,
  10 AS committed_quantity,
  1001 AS product_id,
  'Safety Helmet' AS product_name,
  'STK' AS entry_origin,
  CURRENT_DATE AS load_date

LIMIT 0  -- Returns no rows, schema only
