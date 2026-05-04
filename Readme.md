# Sales Dashboard — Brazilian E-Commerce (Olist)

End-to-end SQL + Power BI demo using the public **Olist Brazilian E-Commerce** dataset (~100K orders, 2016–2018).

![Dashboard overview](screenshots/dashboard_overview.png)

## What it does

- Loads 9 raw CSVs into a SQLite database (~110K fact rows after joins).
- Builds a flat `fact_sales` view with order, customer, product, seller, and review columns.
- Connects Power BI to SQLite via ODBC and renders a single-page dashboard with KPI cards, monthly trend, top categories, and top states.

## Headline numbers

| KPI | Value |
|-----|-------|
| Total revenue (delivered) | **R$ 13.28M** |
| Total orders | **96,478** |
| Average order value | **R$ 137.65** |
| Average review score | **4.08 / 5** |

## Stack

- **Python 3** + `pandas` — CSV → SQLite loader
- **SQLite** — analytical store (`olist.db`)
- **SQL** — joins, CTEs, window-style aggregations, view
- **Power BI Desktop** — data model + DAX measures + visuals
- **SQLite ODBC Driver** (ch-werner.de/sqliteodbc) — Power BI ↔ SQLite

## Repository layout

```
.
├── data/                      # raw CSVs (gitignored — see Setup)
├── load_to_sqlite.py          # CSV → olist.db loader
├── sql/
│   ├── 01_revenue_by_month.sql
│   ├── 02_top_categories.sql
│   ├── 03_revenue_by_state.sql
│   ├── 04_kpi_summary.sql
│   └── 05_fact_sales_view.sql # CREATE VIEW fact_sales
├── pbix/
│   └── sales_dashboard.pbix
└── screenshots/
    └── dashboard_overview.png
```

## Setup

1. **Download dataset** — Kaggle: *Brazilian E-Commerce Public Dataset by Olist*. Unzip 9 CSVs into `data/`.
2. **Install Python deps**

   ```bash
   pip install pandas
   ```

3. **Build the database**

   ```bash
   python load_to_sqlite.py
   ```

   Produces `olist.db` (~120 MB).

4. **Create the Power BI fact view**

   ```bash
   sqlite3 olist.db < sql/05_fact_sales_view.sql
   ```

5. **Open `pbix/sales_dashboard.pbix`** in Power BI Desktop. Refresh data via the configured ODBC DSN (SQLite3 driver pointing at `olist.db`).

## Dashboard contents

| Visual | Source field(s) | Measure |
|--------|-----------------|---------|
| KPI cards | — | `Total Revenue`, `Total Orders`, `Avg Order Value`, `Avg Review` |
| Revenue trend | `year_month` | `Total Revenue` |
| Top 10 categories | `category_en` | `Total Revenue` (Top N filter) |
| Top 10 states | `customer_state` | `Total Revenue` (Top N filter) |

DAX measures live in the `fact_sales` table inside the .pbix file.

## Notes

- All metrics are computed only over `order_status = 'delivered'` to exclude cancelled / pending orders.
- `fact_sales` is intentionally denormalised — Power BI gets a single flat table for performance.
- Dataset is from a real Brazilian marketplace; values are in BRL.
