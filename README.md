# Retail Sales Analysis — SQL Project

A beginner-friendly SQL portfolio project simulating an online retail store's sales data. It covers the full workflow from schema design through business-focused analysis, using core SQL concepts: joins, aggregation, subqueries, `CASE` logic, and window functions.

## Project Overview

The database models a small retail business with customers, products, orders, and order line items. The queries answer realistic business questions such as:

- Who are our top customers by spend?
- Which product categories generate the most revenue?
- How is revenue trending month over month?
- Which products have never sold?
- How do customers segment into value tiers?

## Entity Relationship Diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : includes

    CUSTOMERS {
        int customer_id PK
        string first_name
        string last_name
        string email
        string city
        date signup_date
    }
    PRODUCTS {
        int product_id PK
        string product_name
        string category
        numeric price
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        date order_date
        string status
    }
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        numeric unit_price
    }
```

## Files

| File | Description |
|---|---|
| `schema.sql` | Table definitions (customers, products, orders, order_items) with primary/foreign keys |
| `seed_data.sql` | Sample data — 15 customers, 15 products, 30 orders, 42 order line items |
| `queries.sql` | 15 analysis queries, organized from basic filtering to window functions |
| `retail_sales.db` | Pre-built SQLite database (schema + data already loaded) — open directly, no setup needed |

## Tools Used

SQL (SQLite dialect — standard syntax, easily portable to PostgreSQL/MySQL with minor tweaks to date functions).

## How to Run

**Option 1 — use the pre-built database**

```bash
sqlite3 retail_sales.db
.read queries.sql
```

**Option 2 — build it from scratch**

```bash
sqlite3 retail_sales.db < schema.sql
sqlite3 retail_sales.db < seed_data.sql
sqlite3 retail_sales.db < queries.sql
```

Any SQLite GUI (e.g., DB Browser for SQLite) also works — just open `retail_sales.db` directly.

## Sample Insight

Running the revenue-by-category query shows **Electronics** ($609.88) and **Home & Kitchen** ($549.90) as the top two revenue-generating categories, driven largely by repeat orders on wireless earbuds and the espresso maker — while Apparel and Sports trail closely behind despite fewer total transactions, thanks to higher-priced items like running shoes and adjustable dumbbells.

## Skills Demonstrated

Relational schema design, primary/foreign key relationships, aggregate functions, `GROUP BY`/`HAVING`, multi-table joins, correlated and non-correlated subqueries, `CASE` statements for segmentation, and window functions (`RANK`, running totals).
