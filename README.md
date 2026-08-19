# AI Talent Marketplace Product Analytics

A synthetic product data science portfolio project that models an AI talent marketplace.

**This project is not affiliated with Mercor and does not use real Mercor data.**

## Skills demonstrated

- MySQL relational database design
- Product funnel analysis
- A/B experiment analysis
- Statistical significance testing in Python
- Time-to-hire analysis
- Candidate experience analysis
- Gradient Boosting baseline model
- Power BI-ready measures

## Architecture

MySQL → SQL product analytics → Python statistical analysis / ML → Power BI

## Database setup

Run these scripts in MySQL Workbench in order:

1. `sql/01_create_database.sql`
2. `sql/02_insert_data.sql`
3. `sql/03_product_analytics.sql`

The database contains 1,200 synthetic candidates.

## Ranking experiment

Candidates are assigned to:

- `existing_ranking`
- `new_ranking`

The analysis compares applicant-to-hire conversion, time-to-hire, and candidate experience.

## Python setup

Install dependencies:

```bash
pip install -r requirements.txt
```

Set the MySQL password as an environment variable instead of putting it in source code.

PowerShell:

```powershell
$env:MYSQL_PASSWORD="your_password"
```

Run:

```bash
python python/mysql_analysis.py
```

## Repository structure

```text
AI-Talent-Marketplace-Product-Analytics/
├── README.md
├── requirements.txt
├── .gitignore
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_insert_data.sql
│   └── 03_product_analytics.sql
├── python/
│   └── mysql_analysis.py
└── powerbi/
    └── powerbi_measures.dax
```

All data is synthetic and generated only for portfolio demonstration.
