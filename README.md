# E-commerce Sales Analysis

## Project overview
A beginner-friendly SQL portfolio project that analyzes a sample e-commerce dataset using PostgreSQL 17.

## Files
- `customers.csv` — customer details
- `products.csv` — product catalogue and prices
- `orders.csv` — order dates, customers and status
- `order_items.csv` — products, quantities and discounts in each order
- `01_ecommerce_analysis.sql` — table creation and analysis queries

## Questions explored
- What are delivered orders, units sold and net sales?
- How do sales change month by month?
- Which product categories and products generate the most sales?
- Which customers and cities contribute the most sales?
- How can order values be grouped into high, medium and low segments?

## Tools
PostgreSQL 17, pgAdmin 4, SQL, CSV

## How to run
1. Create a PostgreSQL database named `ecommerce_sales`.
2. Open `01_ecommerce_analysis.sql` in pgAdmin's Query Tool and run the table-creation section.
3. Import each CSV into its matching table (`customers`, `products`, `orders`, `order_items`) using pgAdmin Import/Export Data.
4. Run the analysis queries in the SQL file.

## Dataset note
This is synthetic sample data created for learning and portfolio demonstration. It does not represent a real company or real customers.
