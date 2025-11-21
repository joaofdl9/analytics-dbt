{{ config(
	tags=["financial_controlling", "cost"],
	materialized='table'
) }}

WITH
	fact_stock_expense AS (

	SELECT

	*

	FROM

	{{ ref('staging_stock_expense') }}
)

SELECT * FROM fact_stock_expense
