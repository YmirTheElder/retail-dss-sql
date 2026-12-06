# Retail Decision Support System (SQLite)

A relational database schema and set of analytical SQL queries designed to support inventory control, supplier evaluation, and sales reporting for a retail operation.

## Structure

- `sql/schema.sql` — Relational schema (`Suppliers`, `Categories`, `Products`, `Customers`, `Orders`, `Order_Items`) with foreign key constraints and reorder-level tracking.
- `sql/populate.sql` — Synthetic sample dataset for testing and query benchmarking.
- `sql/queries.sql` — 10 decision-support queries covering:
  - **Inventory & Supply Chain:** low-stock alerts, supplier performance by category, inventory valuation, estimated stockout revenue loss, and single-supplier dependency risk.
  - **Sales & Revenue:** top sellers (volume vs. revenue), monthly revenue trends, category profitability, basket size / average order value (AOV), and regional revenue distribution.

## Quick Start

```bash
sqlite3 retail_dss.db < sql/schema.sql
sqlite3 retail_dss.db < sql/populate.sql
sqlite3 retail_dss.db < sql/queries.sql
```
