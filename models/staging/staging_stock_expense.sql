{{ config(materialized='table') }}

WITH

    stock_movements AS (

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

    FROM {{ ref('source_stock_movements') }}

    ),

    cost_centers AS (

        SELECT
            company_id,
            cost_center_id,
            cost_center_name

        FROM {{ ref('source_cost_centers') }}

    ),

	stock_requisitions AS (

	SELECT
	    company_id,
        requisition_number,
        requisition_sequence,
        product_id,
        requested_quantity

	FROM {{ ref('source_stock_requisitions') }}

	),

	users AS (

	SELECT
		user_id,
        full_name

	FROM {{ ref('source_users') }}

	),

	product_families AS (

	SELECT
		company_id,
		family_id,
		family_name

	FROM {{ ref('source_product_families') }}

	),

	products AS (

	SELECT
		company_id,
		family_id,
		product_id,
		product_name,
        origin_code,
        unit_of_measure

	FROM {{ ref('source_products') }}

	),

    product_classification AS (

	SELECT
	    product_id,
		product_description,
		safety_group,
		safety_responsible

	FROM {{ ref('source_product_classification') }}

	),

    cost_center_mapping AS (

    SELECT
	    cost_center_family_id,
		cost_center_id,
        new_cost_center_id,
		cost_center_family_name,
		new_cost_center_name

	FROM {{ ref('source_cost_center_mapping') }}

	),

    stock_expense AS (

        SELECT
            -- Identificadores
            sm.company_id,
			sm.branch_id,
            sm.department_id,

            -- Datas
            sm.movement_date,

            -- Valores e quantidades
            sm.amount,
            sm.quantity,
            sm.amount / sm.quantity                     AS average_unit_price,

            -- Centro de custo
            cc.cost_center_id,
            cc.cost_center_name,

            -- Usuário requisitante
            sm.requester_id,
            u.full_name                                 AS requester_name,

            -- Requisição
            sm.requisition_number,

            -- Produto
            sm.product_id,
            p.product_name,
            sr.requested_quantity,

            -- Família do produto
            p.family_id,
            pf.family_name,

            -- Classificação adicional
            pc.safety_group,
            pc.safety_responsible,

            -- Agrupamento de centro de custo
            ccm.cost_center_family_id,
            ccm.new_cost_center_id,
		    ccm.cost_center_family_name,
		    ccm.new_cost_center_name,

            -- Outros atributos
            p.unit_of_measure,
            sm.transaction_type,
			sm.load_date

        FROM stock_movements sm

        -- Enriquecendo com dados de Centro de Custo
        LEFT JOIN cost_centers cc
		ON cc.company_id = sm.company_id
    	AND cc.cost_center_id = sm.cost_center_id

        -- Enriquecendo com dados da Requisição
        LEFT JOIN stock_requisitions sr
    	ON sr.company_id = sm.company_id
    	AND sr.requisition_number = sm.requisition_number
    	AND sr.requisition_sequence = sm.requisition_sequence

        -- Enriquecendo com dados do Usuário
        LEFT JOIN users u
		ON u.user_id = sm.requester_id

        -- Enriquecendo com dados do Produto
		LEFT JOIN products p
    	ON p.company_id = sm.company_id
    	AND p.product_id = sm.product_id

        -- Enriquecendo com dados da Família do Produto
		LEFT JOIN product_families pf
    	ON pf.company_id = sm.company_id
    	AND pf.family_id = p.family_id

        -- Aplicando classificação adicional de Produtos
        LEFT JOIN product_classification pc
        ON pc.product_id::int = sm.product_id::int

        -- Aplicando agrupamento de Centro de Custo
        LEFT JOIN cost_center_mapping ccm
        ON ccm.cost_center_id::int = sm.cost_center_id::int

        -- Filtros de negócio
        WHERE sm.company_id = '1'                                           -- Apenas empresa 1
        AND   sm.branch_id = '4'                                            -- Apenas filial 4
        AND   sm.movement_date >= '20230101'                                -- Movimentos a partir de 2023
        AND   sm.is_outbound = 'S'                                          -- Apenas saídas de estoque
        AND   (p.origin_code IN ('402','410')
               OR pf.family_id IN ('111','112','152','113'))                -- Filtro por origem ou família específica
        AND   p.family_id NOT IN ('40206','40201')                          -- Exclusão de famílias específicas
        AND   sm.transaction_type IN ('90250','9025C','9025A')              -- Tipos de transação específicos

    )

    SELECT * FROM stock_expense
