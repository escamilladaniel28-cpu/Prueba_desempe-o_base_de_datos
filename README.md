```# EcoMarket Riwi S.A.S. — Relational Database Project

## Project description

EcoMarket Riwi S.A.S. is a fresh-food distribution company that previously
managed its entire operation in a single Excel file, shared across purchasing,
logistics, inventory, and sales teams. This led to duplicated clients,
inconsistent city/category names, and unreliable reports.

This project analyzes the raw dataset, applies normalization up to Third
Normal Form (3NF), designs an Entity-Relationship model, and implements a
relational database that stores the information consistently and supports
the business's real reporting needs.

## Technologies

- SQL (DDL / DML / DQL)
- MySQL 8.0
-Draw.io
## Database engine

**MySQL 8.0** — all scripts in this project were written for and tested
against a real MySQL 8.0 server ( `utf8mb4` charset), including
schema creation, data loading, the 6 business queries, insert/update/delete
operations, the two views, and the stored procedure.

Database name: `bd_milton_escamilla_esthercita`

## Normalization process

See [`normalizacion.md`](normalizacion.md) for the full analysis:
initial state, problems found, transformations applied (1NF → 2NF → 3NF),
and the justification for each design decision (in particular, why `city` is
modeled at the order level rather than the client level, why `unit_price` and
`category` moved to the products table, and why `stock` was separated into
its own table).

## Database schema

8 tables, all prefixed with `eco_`:

- `eco_cities`
- `eco_clients`
- `eco_categories`
- `eco_distribution_centers`
- `eco_products`
- `eco_orders`
- `eco_order_details`
- `eco_inventory`

Full DDL with PK / FK / UNIQUE / NOT NULL / CHECK constraints:
[`sql/ddl.sql`](sql/ddl.sql)

## Entity Relationship Diagram

- Rendered image: [`er_diagram.png`](er_diagram.png)

## Database creation instructions

```bash
mysql -u root -p < sql/ddl.sql
```

This creates the database `bd_milton_escamilla_esthercita`

## SQL query explanation

[`sql/queries.sql`](sql/queries.sql) contains the 6 required business
queries:

1. Available inventory per product (supply planning)
2. Order history by city (commercial volume by region)
3. Total revenue by category (financial reporting)
4. Products with lowest stock (restocking alerts)
5. Clients with the most orders (most active clients)
6. Economic value of inventory per distribution center

[`sql/dml.sql`](sql/dml.sql) contains the required DML operations:
inserting a new client with an associated order, updating a distribution
center's information, and deleting a product with no associated orders
(demonstrating that the FK constraint blocks deletion of referenced
products).

[`sql/extra_views.sql`](sql/extra_views.sql)
contains the extra-credit deliverables:

- `eco_vw_sales_by_city_client` — revenue/orders grouped by city and client
- `eco_vw_product_performance` — units sold, revenue, and remaining stock per product
- `eco_get_clients(p_client_id)` — a stored procedure (`CALL eco_get_clients(3)`
  / `CALL eco_get_clients(NULL)`): returns all clients when called with
  `NULL`, or a single client when called with an ID

## Developer information

- **Developer:** Milton Daniel Escamilla Carreño
- **Bootcamp:** Riwi — Basic Development Route, Barranquilla
- **Team / capstone project:** Knowledge Leaders
- **Role:** Data Analyst (ER diagram, database modeling, SQL structure)
- **GitHub:** [escamilladaniel28-cpu](https://github.com/escamilladaniel28-cpu)
