{{
  config(
    tags=["financial_controlling", "accounts_receivable"],
    materialized='table'
  )
}}

/*
  Fact table for accounts receivable
  Tracks customer receivables and payment movements
  Grain: One row per receivable movement
*/

WITH accounts_receivable AS (

  SELECT
    -- Customer information
    customer_id,

    -- Dates
    issue_date,
    entry_date,
    current_due_date,
    movement_date,

    -- Identification
    company_id,
    branch_id,
    receivable_number,
    receivable_type_code,
    receivable_status,

    -- Financial institution
    bank_id,
    bank_name,
    collection_portfolio_id,
    collection_portfolio_name,

    -- Transaction
    transaction_code,

    -- Values - Receivable
    open_amount,
    original_amount,

    -- Origin documents
    sales_invoice_branch_id,
    sales_invoice_number,
    sales_invoice_series,

    purchase_invoice_supplier_id,
    purchase_invoice_branch_id,
    purchase_invoice_number,
    purchase_invoice_series,

    -- Movement details
    net_payment_amount,
    movement_transaction_code,
    movement_document_number,
    movement_obs,

    -- Aging and charges
    overdue_days,
    interest_days,
    discount_amount,
    other_discounts_amount,
    interest_amount,
    late_fee_amount,
    inflation_adjustment_amount,
    other_charges_amount,

    -- Internal control
    internal_account_number,
    movement_sequence,

    -- Technical
    load_date

  FROM {{ ref('staging_accounts_receivable') }}
  WHERE issue_date >= '2025-01-01'  -- Current year filter
)

SELECT * FROM accounts_receivable
