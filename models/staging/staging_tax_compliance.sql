{{ config(materialized='table') }}

/*
  Staging model for tax compliance
  Processes inbound invoices with tax details for compliance validation

  Source tables referenced:
  - Purchase invoices (header and items)
  - Suppliers
  - Products
  - Tax classifications
*/

SELECT
  -- Placeholder: simplified demo model schema
  1 AS company_id,
  1001 AS supplier_id,
  'Supplier ABC' AS supplier_name,
  '001' AS invoice_series_code,
  123456 AS invoice_number,
  CURRENT_DATE AS invoice_entry_date,
  1000.00 AS net_amount,
  56 AS pis_cst_code,
  56 AS cofins_cst_code,
  '000' AS icms_cst_code,
  1.65 AS pis_rate,
  7.6 AS cofins_rate,
  CURRENT_DATE AS load_date_staging

LIMIT 0  -- Returns no rows, schema only
