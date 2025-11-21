# DBT Financial Controlling Models - Demo Repository

This repository demonstrates **dbt data modeling patterns** for financial controlling use cases, featuring anonymized and production-ready SQL transformations.

## 📦 What's Inside

Four complete **fact table models** showcasing different financial controlling scenarios:

| Model | Business Purpose | Key Features |
|-------|-----------------|--------------|
| **fact_stock_expense** | Material consumption tracking | Cost center allocation, PPE management, inventory control |
| **fact_budget_entries** | Journal entries & budget tracking | Chart of accounts, cost allocation, expense categorization |
| **fact_tax_compliance** | Tax validation & audit | PIS/COFINS/ICMS/IPI rules, automated compliance checks |
| **fact_accounts_receivable** | Customer receivables management | Aging analysis, payment tracking, cash flow forecasting |

## 🏗️ Architecture

```
┌─────────────┐
│   Sources   │  Raw data abstraction layer
└──────┬──────┘
       │
┌──────▼──────┐
│   Staging   │  Business logic & transformations
└──────┬──────┘
       │
┌──────▼──────┐
│    Marts    │  Analytics-ready fact tables
└─────────────┘
```

### Design Principles

- **Layered approach**: Source → Staging → Marts
- **Modular transformations**: Each model has clear responsibilities
- **Anonymized data**: All sensitive information removed
- **Production patterns**: Real-world business logic and validations

## 🚀 Quick Start

### Prerequisites
- dbt Core 1.0+
- PostgreSQL/Snowflake/BigQuery connection

### Setup

1. **Clone the repository**
```bash
cd /home/jlima/github/dbt-fat-gasto-estoque-demo
```

2. **Configure connection**
```bash
cp profiles.yml.example ~/.dbt/profiles.yml
# Edit with your database credentials
```

3. **Run models**
```bash
# Run everything
dbt run

# Run specific model
dbt run --select fact_stock_expense

# Run by tag
dbt run --select tag:compliance
```

4. **View documentation**
```bash
dbt docs generate && dbt docs serve
```

## 📊 Model Details

### 1. Stock Expense (`fact_stock_expense`)

Tracks material consumption and costs by cost center.

**Business Questions Answered**:
- Which cost centers have the highest material consumption?
- What's the average cost per unit over time?
- How much is spent on PPE vs maintenance materials?

**Grain**: One row per stock movement (outbound transaction)

### 2. Budget Entries (`fact_budget_entries`)

Consolidates accounting journal entries with cost allocation.

**Business Questions Answered**:
- What are the total expenses by account and cost center?
- How do actual costs compare to budget?
- Which expense categories are growing?

**Grain**: One row per journal entry (aggregated by entry number + cost center)

**Key Features**:
- Automatic expense categorization (PPE, uniforms, chemicals, etc.)
- Cost center hierarchy mapping
- Origin tracking (manual, stock, invoice)

### 3. Tax Compliance (`fact_tax_compliance`)

Validates Brazilian tax calculations on purchase invoices.

**Business Questions Answered**:
- Are taxes calculated correctly on invoices?
- Which invoices fail compliance checks?
- What's the compliance rate by supplier?

**Grain**: One row per invoice line item

**Tax Rules Covered**:
- **PIS/COFINS**: Multiple CST scenarios with rate validation
- **ICMS**: State tax verification and exemptions
- **IPI**: Federal tax on manufactured products
- **Compliance Indicators**: 'Compliant', 'Non-Compliant', 'Not Applicable'

### 4. Accounts Receivable (`fact_accounts_receivable`)

Tracks customer receivables and payment movements.

**Business Questions Answered**:
- What's the aging profile of receivables?
- Which customers have overdue payments?
- What's the expected cash inflow?

**Grain**: One row per receivable movement

**Key Metrics**:
- Overdue days calculation
- Interest and late fees
- Payment history

## 📁 Project Structure

```
dbt-fat-gasto-estoque-demo/
├── models/
│   ├── sources/          # Source layer (8 models)
│   │   ├── sources.yml
│   │   └── source_*.sql
│   ├── staging/          # Transformation layer (4 models)
│   │   ├── staging.yml
│   │   └── staging_*.sql
│   └── marts/            # Analytics layer (4 models)
│       ├── marts.yml
│       ├── fact_stock_expense.sql
│       ├── fact_budget_entries.sql
│       ├── fact_tax_compliance.sql
│       └── fact_accounts_receivable.sql
├── dbt_project.yml
├── README.md
├── MODELAGEM.md          # Technical deep-dive
└── QUICKSTART.md         # Hands-on guide
```

## 🎯 Use Cases by Role

### Financial Controller
- Budget variance analysis (`fact_budget_entries`)
- Cost center performance tracking (`fact_stock_expense`)
- Tax compliance monitoring (`fact_tax_compliance`)

### CFO / Finance Director
- Cash flow forecasting (`fact_accounts_receivable`)
- Expense trend analysis (all models)
- Budget vs actual reporting

### Tax / Compliance Manager
- Tax audit preparation (`fact_tax_compliance`)
- Exception reporting
- Supplier compliance scoring

### Operations Manager
- Material consumption tracking (`fact_stock_expense`)
- Cost per unit analysis
- Department cost allocation

## 🔧 Configuration

### Materialization Strategy
- **Sources**: Views (no storage cost)
- **Staging**: Tables (pre-computed for performance)
- **Marts**: Tables (optimized for BI tools)

### Tags
Use tags to run related models:
```bash
dbt run --select tag:financial_controlling  # All models
dbt run --select tag:compliance             # Tax compliance only
dbt run --select tag:budget                 # Budget models only
```

## 📖 Documentation

- **README.md** (this file): Overview and quick reference
- **MODELAGEM.md**: Technical details, design patterns, SQL deep-dive
- **QUICKSTART.md**: Step-by-step setup and usage examples

## 🌟 Highlights

### Real Business Logic
- Complex tax compliance rules from production system
- Actual expense categorization patterns
- Real-world data quality considerations

### Best Practices Demonstrated
- ✅ Layered architecture (sources → staging → marts)
- ✅ Clear grain definition for each fact table
- ✅ Comprehensive documentation
- ✅ Modular, reusable CTEs
- ✅ Consistent naming conventions

### Production-Ready Patterns
- LEFT JOINs to preserve fact table completeness
- NULL handling and COALESCE logic
- Calculated metrics (aging, compliance status, etc.)
- Defensive CASE statements

## 🎓 Learning Resources

This repository demonstrates:
- **Star schema design**: Facts + dimensions
- **Slowly changing dimensions**: Cost center mapping
- **Data quality**: Validation logic in models
- **Business rules as code**: Tax compliance rules
- **Incremental models**: Date filtering patterns

## 📝 Notes

- All data is **anonymized** for demonstration
- Models are **simplified** but representative of production complexity
- SQL patterns are **database-agnostic** (with minor syntax variations)
- Designed for **learning** and **reference**

## 🤝 Contributing

This is a demo repository. To adapt for your use case:
1. Adjust source table references
2. Modify business rules and filters
3. Add/remove fields as needed
4. Implement data tests (not_null, unique, relationships)

## 📄 License

Demonstration project for educational purposes.

---

**Tags**: `#dbt` `#datamodeling` `#analytics` `#financialcontrolling` `#sql` `#datawarehouse`
