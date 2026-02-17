# E-Commerce Analytics Pipeline

A production-ready data pipeline built with **dbt (data build tool)** and **PostgreSQL** that transforms raw e-commerce data into business-ready analytics.

## Project Overview

This project demonstrates a complete ELT (Extract, Load, Transform) pipeline for an e-commerce business, transforming raw transactional data into actionable business insights.

## Architecture
```
Raw Data (PostgreSQL)
    ↓
Staging Layer (Views)     ← Clean & standardize
    ↓
Marts Layer (Tables)      ← Business-ready analytics
```

## Tech Stack

- **dbt Core** - Data transformation framework
- **PostgreSQL** - Database
- **SQL** - Transformation logic
- **Git** - Version control

## Project Structure
```
ecommerce_analytics/
├── models/
│   ├── staging/              # Clean raw data
│   │   ├── stg_customers.sql
│   │   ├── stg_orders.sql
│   │   ├── stg_payments.sql
│   │   └── schema.yml
│   └── marts/                # Business analytics
│       ├── dim_customers.sql
│       ├── fct_orders.sql
│       ├── customer_cohorts.sql
│       ├── payment_method_analysis.sql
│       ├── daily_revenue.sql
│       └── schema.yml
├── macros/
│   └── calculate_percentage.sql
├── dbt_project.yml
└── README.md
```

## Data Models

### Staging Layer
| Model | Description |
|-------|-------------|
| `stg_customers` | Cleaned customer data |
| `stg_orders` | Standardized order records |
| `stg_payments` | Normalized payment data |

### Marts Layer
| Model | Type | Description |
|-------|------|-------------|
| `dim_customers` | Table | Customer dimension with lifetime value and segmentation |
| `fct_orders` | Table | Order facts enriched with customer and payment data |
| `customer_cohorts` | Table | Monthly cohort analysis with retention metrics |
| `payment_method_analysis` | Table | Revenue breakdown by payment method |
| `daily_revenue` | Incremental | Daily revenue metrics (incremental model) |

## Key Features

- ✅ **Dimensional modeling** - Fact and dimension tables following Kimball methodology
- ✅ **Data quality tests** - Uniqueness, not null, referential integrity, accepted values
- ✅ **Incremental models** - Efficient processing of large datasets
- ✅ **Custom macros** - Reusable SQL logic
- ✅ **Documentation** - Full column and model documentation
- ✅ **Customer segmentation** - VIP, Regular, One-Time, No Orders
- ✅ **Cohort analysis** - Monthly customer cohort tracking

## Data Lineage
```
raw_customers ──→ stg_customers ──→ dim_customers ──→ customer_cohorts
raw_orders    ──→ stg_orders    ──→ fct_orders    ──→ daily_revenue
raw_payments  ──→ stg_payments  ──→ payment_method_analysis
```

## Getting Started

### Prerequisites
- Python 3.8+
- PostgreSQL
- dbt-postgres

### Installation

1. Clone the repository:
```bash
   git clone https://github.com/yourusername/ecommerce-analytics.git
   cd ecommerce-analytics
```

2. Install dbt:
```bash
   pip install dbt-postgres
```

3. Set up your profile in `~/.dbt/profiles.yml`:
```yaml
   ecommerce_analytics:
     target: dev
     outputs:
       dev:
         type: postgres
         host: localhost
         port: 5432
         user: your_username
         password: your_password
         dbname: your_database
         schema: dbt_dev
         threads: 4
```

4. Load raw data using the SQL scripts in `/setup/raw_data.sql`

5. Run the pipeline:
```bash
   dbt deps
   dbt build
```

### Running the Project
```bash
# Run all models
dbt run

# Run tests
dbt test

# Run models and tests together
dbt build

# Generate and serve documentation
dbt docs generate
dbt docs serve
```

## Business Insights Enabled

- **Customer Lifetime Value** - Total revenue per customer
- **Customer Segmentation** - VIP, Regular, One-Time buyers
- **Cohort Analysis** - Retention by signup month
- **Revenue Trends** - Daily revenue with payment method breakdown
- **Return Rate** - Percentage of returned orders

## Author

Your Name  
Amamihe Jefferson Enyinnah

[//]: # ([LinkedIn]&#40;https://linkedin.com/in/yourprofile&#41; | [GitHub]&#40;https://github.com/yourusername&#41;)