# E-Commerce Data Pipeline (Medallion Architecture)

A full **bronze → silver → gold** data pipeline in **T-SQL (SQL Server)** built on the
[Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

Raw CSVs land in **bronze** untouched → cleaned and typed in **silver** → business-ready
dimensions and facts in **gold** (star schema as views).

```
archive/*.csv  ──►  BRONZE  ──►  SILVER  ──►  GOLD
                   raw copy     typed,        dims + facts
                   (no logic)   cleaned,      (joins, metrics,
                                PKs, flags    YES/NO labels)
```

## Repository layout

Scripts are numbered in **execution order**:

| # | File | What it does |
|---|------|--------------|
| 01 | `01_Initialization.sql` | Drops/creates database `E-commerce` + schemas `bronze`, `silver`, `gold` |
| 02 | `02_Create_Bronze_Tables.sql` | DDL for the 9 raw bronze tables |
| 03 | `03_Load_Bronze.sql` | Stored proc `dbo.Load_bronze` — bulk-inserts all 9 CSVs into bronze (timing + error handling) |
| 04 | `04_Create_Silver_Tables.sql` | DDL for the 9 silver tables with **primary keys** |
| 05 | `05_Silver_Transform_Reference.sql` | Reference copy of the original transformation SELECTs |
| 06 | `06_Load_Silver.sql` | Stored proc `dbo.Load_silver` — bronze → silver (TRIM/NULLIF, type conversion, 1/0 flags) |
| 07 | `07_Build_Gold.sql` | Creates the 5 gold **views** (3 dims + 2 facts) |
| 08 | `08_Create_Indexes.sql` | Nonclustered indexes on join keys |
| 09 | `09_DQ_Notes.sql` | Loads `gold.dq_notes` — 19 documented data-quality findings |
| 10 | `10_Tests.sql` | Regression suite: NULLs, duplicates, orphans, silver reconciliation, data previews |

> Raw CSVs are **not** in this repo (119 MB). Download the Olist dataset from Kaggle and
> place the 9 CSVs in `archive/`.

## How to run

1. **Prerequisites:** SQL Server (tested on SQL Server Express 2019+) + SSMS or `sqlcmd`,
   and the Olist CSVs in `archive/`.
2. Run `01` → `02` → `04` (schemas + DDL).
3. Edit the 9 file paths inside `03_Load_Bronze.sql` to match your machine
   (they point at `...\ecommerce-project\archive\*.csv`), then `EXEC dbo.Load_bronze;`
4. `EXEC dbo.Load_silver;` (from `06`).
5. Run `07`, `08`, `09` (gold views, indexes, DQ notes).
6. Run `10_Tests.sql` to verify everything.

## Data layers

### Bronze — raw
Untouched CSVs, all columns `NVARCHAR`/`FLOAT` as loaded. No cleaning, no logic.

### Silver — cleaned
- Every text column: `NULLIF(TRIM(col),'')` (kills whitespace/empty-string keys)
- Dates converted with `TRY_CONVERT` (invalid → NULL, never a crash)
- Business flags as **INT 1/0**: `missing_approval`, `has_shipped`, `has_delivered`, `free_shipping`
- Primary keys on all 9 tables; row counts reconcile 1:1 with bronze (geolocation is the one intentional dedupe)

### Gold — business model (star schema, served as views)
| View | Grain | Rows |
|------|-------|------|
| `gold.dim_customers` | 1 row per customer | 99,441 |
| `gold.dim_orders` | 1 row per order | 99,441 |
| `gold.dim_products` | 1 row per product | 32,951 |
| `gold.fact_order_items` | 1 row per **item** (revenue = price + freight) | 112,650 |
| `gold.fact_orders` | 1 row per order (payment rollup, avg review score, `days_to_deliver`, `late_delivery`) | 99,441 |

Conventions:
- Silver flags are `1/0`; gold renders them `'YES'/'NO'` via `CASE`
- 1-to-many data (payments, reviews) is **aggregated in subqueries** before joining — no fan-out
- Views recompute on every query — no materialization step needed

### DQ notes
`gold.dq_notes` documents 19 findings (missing approval timestamps, orders with no
payments, zero-weight products, 610 products with no category, geo misses, …) with
severity, count, and the decision taken in gold.

## Key numbers

| Metric | Value |
|--------|-------|
| Orders | 99,441 |
| Order items | 112,650 |
| Late deliveries | 7,827 |
| Free-shipping items | 383 |
| Products with no category | 610 (→ `Uncategorized`) |
| DQ notes | 19 |

## Schema overview

```
customers ──< orders ──< order_items >── products
                │            └──> sellers
                ├──< payments
                └──< reviews
geolocation (zip → lat/lng, joined into dim_customers)
category_name_translation (pt → en, joined into dim_products)
```
