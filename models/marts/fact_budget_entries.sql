{{
  config(
    tags=["financial_controlling", "budget"],
    materialized='table'
  )
}}

/*
  Fact table for budget and accounting entries
  Tracks journal entries with cost center allocation and product classifications
*/

WITH budget_entries AS (

  SELECT
    -- Primary identification
    company_id,
    branch_id,
    entry_number,
    CAST(entry_date AS DATE) AS entry_date,

    -- Chart of accounts
    debit_account_code,
    debit_account_name,
    credit_account_code,
    credit_account_name,

    -- Cost center allocation
    cost_center_id,
    cost_center_name,
    cost_center_family_id,
    cost_center_family_name,
    new_cost_center_id,
    new_cost_center_name,

    -- Entry classification
    entry_complement,
    entry_origin,
    CASE entry_origin
      WHEN 'STK' THEN 'Stock Movement'
      WHEN 'PUR' THEN 'Purchase Invoice'
      WHEN 'MAN' THEN 'Manual Entry'
      WHEN 'SAL' THEN 'Sales Invoice'
      ELSE 'To Validate'
    END AS entry_origin_desc,

    -- Requester information
    requester_user_id,
    requester_user_name,
    requisition_number,

    -- Product classification
    product_family_id,
    product_family_name,

    -- Financial values
    entry_amount,
    SUM(committed_quantity) AS committed_quantity,

    -- Product and grouping
    product_id,
    product_name,

    -- Business grouping logic
    COALESCE(
      CASE WHEN safety_group_owner <> 1 THEN safety_group_owner ELSE NULL END,
      CASE
        WHEN credit_account_code IN ('41701','43561') OR debit_account_code IN ('41701','43561')
          THEN 'Chemical Products'
        WHEN credit_account_code IN ('42060') OR debit_account_code IN ('42060')
          THEN 'Industrial Cleaning'
        WHEN credit_account_code IN ('42064') OR debit_account_code IN ('42064')
          THEN 'Laundry Cleaning'
        WHEN credit_account_code IN ('41410','42560') OR debit_account_code IN ('41410','42560')
          THEN 'PPE - Personal Protective Equipment'
        WHEN credit_account_code IN ('42570','41420') OR debit_account_code IN ('42570','41420')
          THEN 'Uniforms'
        WHEN (credit_account_code IN ('41680') OR debit_account_code IN ('41680')) AND entry_origin = 'STK'
          THEN 'Disposables'
        WHEN credit_account_code IN ('41680') OR debit_account_code IN ('41680')
          THEN 'Consumables'
        ELSE 'To Validate'
      END
    ) AS expense_group,

    safety_category AS expense_subgroup,

    -- Additional fields
    CONCAT(entry_number, COALESCE(cost_center_id, 'no_cc')) AS entry_cc_key,
    invoice_number,
    supplier_id,

    -- Technical fields
    load_date,
    credit_classification,
    debit_classification

  FROM {{ ref('staging_budget_entries') }}

  GROUP BY
    entry_number,
    company_id,
    branch_id,
    entry_date,
    debit_account_code,
    debit_account_name,
    credit_account_code,
    credit_account_name,
    entry_amount,
    cost_center_id,
    cost_center_name,
    entry_complement,
    entry_origin,
    entry_origin_desc,
    requester_user_id,
    requester_user_name,
    requisition_number,
    product_id,
    product_name,
    product_family_id,
    product_family_name,
    cost_center_family_id,
    cost_center_family_name,
    new_cost_center_id,
    new_cost_center_name,
    load_date,
    credit_classification,
    debit_classification,
    expense_group,
    expense_subgroup,
    entry_cc_key,
    invoice_number,
    supplier_id,
    safety_group_owner,
    safety_category
)

SELECT * FROM budget_entries
