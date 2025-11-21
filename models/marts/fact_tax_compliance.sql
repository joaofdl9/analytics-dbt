{{
  config(
    tags=["financial_controlling", "tax", "compliance"],
    materialized='table'
  )
}}

/*
  Fact table for tax compliance validation
  Validates tax calculations (PIS, COFINS, ICMS, IPI) on inbound invoices
  Each row represents one invoice line item with compliance validations
*/

WITH fiscal_compliance AS (

  SELECT
    -- Invoice identification
    company_id,
    supplier_id,
    branch_id,
    supplier_name,
    invoice_series_code,
    invoice_number,
    invoice_entry_date,

    -- Transaction classification
    transaction_type_code,
    transaction_type_desc,
    product_family_id,
    product_family_name,
    product_unified_code,
    product_unified_desc,

    -- Financial values
    net_amount,
    transaction_origin,
    received_quantity,
    invoice_issue_date,

    -- Item details
    invoice_item_sequence,
    entered_quantity,
    unit_of_measure,
    unit_price,
    accounting_value,

    -- Tax codes and rates
    tax_regime_code,
    pis_cst_code,
    cofins_cst_code,
    icms_cst_code,
    ipi_cst_code,

    icms_rate,
    pis_rate,
    cofins_rate,
    ipi_rate,

    -- Tax values
    icms_value,
    pis_value,
    cofins_value,
    ipi_value,

    -- Tax bases
    pis_base,
    cofins_base,
    icms_base,
    ipi_base,

    -- Additional tax fields
    discount_value,
    other_expenses,
    ipi_exemption_value,

    -- Calculated compliance base
    (accounting_value - icms_value - COALESCE(icms_no_doc_value, 0)) AS compliance_base,

    -- Technical fields
    load_date_staging,
    load_date_invoice,

    -- PIS/COFINS Compliance Rules
    CASE
      WHEN pis_cst_code IN (70,72,74,98) AND cofins_cst_code IN (70,72,74,98)
      THEN
        CASE
          WHEN pis_rate = 0 AND pis_base = 0 AND pis_value = 0
            AND cofins_rate = 0 AND cofins_base = 0 AND cofins_value = 0
          THEN 'Compliant'
          ELSE 'Non-Compliant'
        END
      ELSE 'Not Applicable'
    END AS pis_cofins_rule_01,

    CASE
      WHEN pis_cst_code = 56 AND cofins_cst_code = 56
        AND product_family_id LIKE '6%'
        AND invoice_series_code IN ('INV','UNI','UND','SRV','DLV')
      THEN
        CASE
          WHEN tax_regime_code <> '000' AND tax_regime_code <> '090'
            AND pis_rate = 1.65 AND pis_base = accounting_value
            AND pis_value = ROUND(pis_base * (pis_rate / 100), 2)
            AND cofins_rate = 7.6 AND cofins_base = accounting_value
            AND cofins_value = ROUND(cofins_base * (cofins_rate / 100), 2)
          THEN 'Compliant'
          WHEN tax_regime_code = '000'
            AND pis_rate = 1.65 AND pis_base = accounting_value - icms_value
            AND pis_value = ROUND(pis_base * (pis_rate / 100), 2)
            AND cofins_rate = 7.6 AND cofins_base = accounting_value - icms_value
            AND cofins_value = ROUND(cofins_base * (cofins_rate / 100), 2)
          THEN 'Compliant'
          ELSE 'Non-Compliant'
        END
      ELSE 'Not Applicable'
    END AS pis_cofins_rule_03,

    -- ICMS Compliance Rules
    CASE
      WHEN RIGHT(icms_cst_code::TEXT, 2) = '00'
      THEN
        CASE
          WHEN icms_rate > 0 AND icms_base > 0
            AND icms_value = ROUND(icms_base * (icms_rate / 100), 2)
          THEN 'Compliant'
          ELSE 'Non-Compliant'
        END
      ELSE 'Not Applicable'
    END AS icms_rule_01,

    CASE
      WHEN RIGHT(icms_cst_code::TEXT, 2) IN ('40','41')
      THEN
        CASE
          WHEN icms_rate = 0 AND icms_base = 0 AND icms_value = 0
          THEN 'Compliant'
          ELSE 'Non-Compliant'
        END
      ELSE 'Not Applicable'
    END AS icms_rule_02,

    -- IPI Compliance Rules
    CASE
      WHEN RIGHT(ipi_cst_code::TEXT, 2) = '00'
        AND product_family_id NOT LIKE '6%'
        AND invoice_series_code IN ('UNI','INV','IMP','EXP')
      THEN
        CASE
          WHEN ipi_base = accounting_value
            AND ipi_value > 0
            AND ipi_exemption_value = 0
          THEN 'Compliant'
          ELSE 'Non-Compliant'
        END
      ELSE 'Not Applicable'
    END AS ipi_rule_01

  FROM {{ ref('staging_fiscal_compliance') }}
)

SELECT * FROM fiscal_compliance
