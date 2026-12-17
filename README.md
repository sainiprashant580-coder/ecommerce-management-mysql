# ShopSphere – E-commerce Order & Inventory Management Database

## Project Overview

ShopSphere is a MySQL-based E-commerce Order and Inventory Management Database designed to manage the core operations of an online retail business.

The project focuses on relational database design, data management, transaction processing, inventory monitoring, business reporting, database security and performance optimization.

It uses sample business data to demonstrate how an e-commerce database can manage customers, products, suppliers, orders, payments, shipments, refunds and inventory.

## Business Problem

An e-commerce business handles multiple interconnected operations. Managing customer information, product details, stock levels, orders and payments independently can lead to data inconsistencies and inefficient reporting.

ShopSphere addresses these challenges through a structured relational database with appropriate relationships, constraints, automation and reporting queries.

## Project Objectives

- Design a relational database for an e-commerce business.
- Manage customer, product, supplier and order information.
- Implement CRUD operations.
- Maintain data integrity using primary keys, foreign keys and constraints.
- Automate order processing and inventory updates.
- Monitor low-stock products.
- Maintain audit records of important database changes.
- Create business reporting queries and views.
- Apply database security practices.
- Improve query performance using indexes and EXPLAIN.

## Technology Stack

- Database: MySQL
- Database Management Tool: MySQL Workbench
- Query Language: SQL
- Reporting Preparation: MySQL Views for Power BI

## Database Structure

The database is named `shopsphere`.

It contains 16 tables:

| Table | Purpose |
|---|---|
| customers | Customer information |
| addresses | Customer addresses |
| categories | Product categories |
| products | Product details |
| suppliers | Supplier information |
| supplier_products | Supplier-product relationships |
| inventory | Product stock information |
| orders | Customer orders |
| order_items | Products included in orders |
| payments | Payment transactions |
| refunds | Refund records |
| shipments | Shipment and delivery information |
| employees | Employee records |
| stock_movements | Inventory movement history |
| audit_logs | Database change history |
| low_stock_alerts | Automated low-stock alerts |

## Key Features and SQL Concepts

### 1. Database Design
- Relational database structure.
- Primary and foreign keys.
- One-to-many and many-to-many relationships.
- Unique, NOT NULL and CHECK constraints.
- ENUM data types.
- Referential integrity.

### 2. CRUD Operations
- Insert new customers and products.
- Retrieve records using SELECT.
- Update customer, product and order information.
- Manage product and inventory records.

### 3. Advanced SQL Queries
- INNER JOIN and LEFT JOIN.
- Aggregate functions such as SUM, COUNT and AVG.
- GROUP BY and HAVING.
- Subqueries and Common Table Expressions (CTEs).
- CASE statements.
- Window functions including RANK and ROW_NUMBER.
- Date-based reporting.
- Business analysis queries.

### 4. Order Processing Automation
The stored procedure `sp_create_order` supports:
- Customer validation.
- JSON-based order item input.
- Product and stock validation.
- Transaction handling.
- Inventory reduction.
- Stock movement recording.
- Discount and GST calculations.
- Rollback when an SQL error occurs.

### 5. Functions
- `fn_calculate_discount`
- `fn_calculate_gst`

These functions calculate discounts and GST amounts.

### 6. Triggers and Audit Logging
- Product validation triggers.
- Inventory validation triggers.
- Automatic audit logging for product changes.
- Automatic audit logging for inventory changes.

### 7. Inventory Management
- Inventory tracking.
- Low-stock identification.
- Stock movement history.
- Low-stock alert records.
- Automated low-stock checking through a stored procedure.
- Scheduled daily checking using a MySQL event.

### 8. Database Security
- Read-only database user configuration.
- SELECT permissions for reporting access.
- Data integrity checks.

### 9. Performance Optimization
- Index creation for frequently queried columns.
- Composite indexes.
- EXPLAIN query analysis.
- Index inspection using SHOW INDEX.

## Power BI Reporting Preparation

The project includes six reporting views designed to prepare data for future Power BI dashboards.

| View | Purpose |
|---|---|
| vw_powerbi_sales | Sales and product-level reporting |
| vw_powerbi_orders | Order-level reporting |
| vw_powerbi_customers | Customer analysis |
| vw_powerbi_products | Product performance |
| vw_powerbi_payments | Payment analysis |
| vw_powerbi_inventory | Inventory reporting |

**Integration status:** The MySQL reporting views have been created. The Power BI connection and dashboard integration are still pending.

## Project Folder Structure

```text
ecommerce-management-mysql/
│
├── README.md
│
├── sql/
│   └── shopsphere_database.sql
│
├── screenshots/
│
└── .gitignore
```

## How to Use This Project

### Requirements
- MySQL Server 8.0 or a compatible version supporting the SQL features used.
- MySQL Workbench.
- Basic knowledge of SQL.

### Setup Instructions

1. Install and open MySQL Server and MySQL Workbench.
2. Open the SQL script located in the `sql` folder.
3. Review the script and its execution sections.
4. Execute the database creation and table creation statements.
5. Execute the sample data insertion statements.
6. Run the required procedures, functions, triggers, views and indexes.
7. Run the reporting queries to explore the database.

**Important:** This is a development and demonstration script containing test calls and object creation statements. It is not yet a clean, repeatable installation script. Review the script before running it on an existing database. Some statements can change sample records or intentionally test error handling.

## Sample Data

The project uses fictional sample data for demonstration purposes.

No real customer or business records are intended to be included.

## Screenshots

Screenshots demonstrating the database structure, SQL operations, automation and reporting results will be added here.

<!-- Add project screenshots here later. -->

## Current Project Status

- MySQL database development: Completed.
- Database schema and sample data: Implemented.
- SQL operations and business queries: Implemented.
- Stored procedures, functions and triggers: Implemented.
- Inventory monitoring and audit logging: Implemented.
- Reporting views for Power BI: Created.
- Power BI connection and dashboard: Pending.

## Future Improvements

- Complete MySQL-to-Power BI connectivity.
- Build interactive Power BI dashboards.
- Add a clean, repeatable database setup script.
- Expand backup and recovery documentation.
- Add further database performance testing.

## Author

**Prashant Saini**

BCA Graduate | Aspiring Data Analyst

- GitHub: https://github.com/sainiprashant580-coder
- LinkedIn: https://www.linkedin.com/in/prashant-saini-a16012419/

---

*This project was developed as part of my practical learning in SQL, database development and data analytics.*