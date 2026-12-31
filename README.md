# E-Commerce Sales & Customer Analytics Using MySQL

![MySQL](https://img.shields.io/badge/MySQL-8.0%2B-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/Analytics-CTEs%20%7C%20Window%20Functions-0F5C55?style=for-the-badge)
![Database Design](https://img.shields.io/badge/Schema-Normalized%205--Table%20ERD-12239E?style=for-the-badge)
![Automation](https://img.shields.io/badge/Engineering-Views%20%7C%20Indexes%20%7C%20Triggers%20%7C%20ACID-D9B300?style=for-the-badge&logoColor=black)

An end-to-end **MySQL 8.0+ relational database and analytics project** covering normalized schema design, data quality validation, business KPI reporting, CTE & window-function customer segmentation, query optimization (`INDEX` + `EXPLAIN`), reusable `VIEW`s, stored procedures, inventory-safety triggers, and ACID transactions.

---

## Executive Summary

Built on a realistic Indian e-commerce dataset spanning **January 2025 – March 2026** (**12 customers**, **12 products across 5 categories**, **25 orders**, **49 order items**, **25 payments**):

| KPI | Value | Context |
| --- | ---: | --- |
| **Gross Order Value** | **₹585,800** | Across all 25 orders |
| **Net Recognized Revenue** | **₹515,900** | 20 qualifying orders (`Delivered`/`Shipped`/`Processing` + `Successful` payment) |
| **Estimated Gross Profit** | **₹150,100** | **29.09%** profit margin on recognized revenue |
| **Average Order Value (AOV)** | **₹25,795** | Across the 20 qualifying orders |
| **Revenue at Risk / Non-Realized** | **₹69,900** | `₹38,100` Pending · `₹25,000` Failed · `₹6,800` Refunded |
| **Repeat Buyer Rate** | **83.3%** | 10 of 12 customers placed more than 1 order |
| **Top Payment Method** | **UPI (44.6%)** | 9 of 20 successful payments (`₹229,900`) |
| **Payment Reconciliation** | **0 Mismatches** | Every `Payments.amount` matches `SUM(quantity × selling_price)` |

---

## Database Architecture (ERD)

The `ecommerce_analytics` database follows **3NF normalization** with explicit `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, and `CHECK` constraints to enforce data integrity at the database layer.

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : referenced_in
    ORDERS ||--|| PAYMENTS : settled_by

    CUSTOMERS {
        int customer_id PK
        varchar first_name
        varchar last_name
        varchar email UK
        varchar city
        varchar state
        date registration_date
    }

    PRODUCTS {
        int product_id PK
        varchar product_name
        varchar category
        decimal price
        decimal cost
        int stock_quantity
    }

    ORDERS {
        int order_id PK
        int customer_id FK
        date order_date
        varchar order_status
    }

    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal selling_price
    }

    PAYMENTS {
        int payment_id PK
        int order_id FK
        varchar payment_method
        decimal amount
        varchar payment_status
        date payment_date
    }
```

### Integrity & Constraint Highlights
- `Customers.email` enforces `UNIQUE` + `NOT NULL` to prevent duplicate customer accounts.
- `Products` validates non-negative `price`, `cost`, and `stock_quantity` via `CHECK` constraints.
- `Orders.order_status` restricts lifecycle states to `Delivered`, `Shipped`, `Processing`, `Cancelled`, or `Returned`.
- `Order_Items` enforces `UNIQUE (order_id, product_id)` (no duplicate product line per order), `quantity > 0`, and `selling_price >= 0`.
- `Payments` validates allowed `payment_method` values (`UPI`, `Credit Card`, `Debit Card`, `Net Banking`, `Cash on Delivery`) and `payment_status` values (`Successful`, `Pending`, `Failed`, `Refunded`).

---

## Key Business Insights (Verified Query Results)

### 1. Customer Revenue Concentration & Segmentation (`CTE` + `DENSE_RANK()`)

Using `CustomerSales` CTE and `CASE WHEN` tiers (**High Value** ≥ ₹50,000 · **Medium Value** ₹20,000–₹49,999 · **Low Value** < ₹20,000):

| Rank | Customer | City | Recognized Revenue | Segment |
| :---: | --- | --- | ---: | --- |
| 1 | **Rahul Sharma** | Delhi | ₹145,000 | High Value |
| 2 | **Vikash Yadav** | Sonipat | ₹91,000 | High Value |
| 3 | **Karan Mehta** | Chandigarh | ₹74,500 | High Value |
| 4 | **Priya Verma** | Mumbai | ₹68,500 | High Value |
| 5 | Sneha Singh | Bangalore | ₹33,700 | Medium Value |
| 6 | Anjali Mishra | Lucknow | ₹30,000 | Medium Value |
| 7 | Arjun Rao | Hyderabad | ₹26,500 | Medium Value |
| 8 | Amit Kumar | Patna | ₹17,500 | Low Value |
| 9 | Rohan Gupta | Jaipur | ₹10,500 | Low Value |
| 10 | Neha Agarwal | Pune | ₹6,600 | Low Value |
| 10 | Meera Joshi | Indore | ₹6,600 | Low Value |
| 11 | Pooja Das | Kolkata | ₹5,500 | Low Value |

- **Pareto insight:** The **4 High-Value customers (33.3% of base)** generate **₹379,000 — 73.5% of total recognized revenue**.
- `DENSE_RANK()` properly handles the tie at **Rank #10** (Neha Agarwal & Meera Joshi at ₹6,600), keeping Pooja Das at **Rank #11**.

### 2. Category Revenue vs. Profitability

| Category | Paid Revenue | Share of Revenue | Estimated Profit | Profit Margin |
| --- | ---: | ---: | ---: | ---: |
| **Electronics** | ₹348,500 | 67.6% | ₹92,900 | 26.7% |
| **Home Appliances** | ₹78,000 | 15.1% | ₹18,500 | 23.7% |
| **Furniture** | ₹45,000 | 8.7% | ₹16,500 | 36.7% |
| **Fashion** | ₹38,400 | 7.4% | ₹19,200 | **50.0%** |
| **Books** | ₹6,000 | 1.2% | ₹3,000 | **50.0%** |

- **Electronics** drives top-line revenue (**67.6%**) and total profit (**61.9%**), while **Fashion** and **Books** deliver the highest percentage margins (**50.0%**) and volume (`Novel Book`: **19 units**, `T-Shirt`: **14 units**).
- *Analytical note:* The category revenue query intentionally filters only `order_status NOT IN ('Cancelled', 'Returned')` (without `payment_status = 'Successful'`), which adds `₹38,100` in `Pending` orders (`₹554,000` total vs. `₹515,900` paid/recognized).

### 3. Order Lifecycle & Payment Channel Breakdown

**Order Status (25 orders):** `Delivered` (**18**) · `Processing` (**3**) · `Shipped` (**2**) · `Cancelled` (**1**) · `Returned` (**1**)

**Successful Payments by Method (20 orders, ₹515,900):**

| Payment Method | Orders | Revenue | Share |
| --- | :---: | ---: | ---: |
| **UPI** | 9 | ₹229,900 | **44.6%** |
| **Credit Card** | 5 | ₹165,000 | 32.0% |
| **Net Banking** | 2 | ₹68,000 | 13.2% |
| **Debit Card** | 3 | ₹47,500 | 9.2% |
| **Cash on Delivery** | 1 | ₹5,500 | 1.1% |

### 4. Revenue by Year

| Year | Qualifying Orders | Recognized Revenue |
| :---: | :---: | ---: |
| **2025** (Jan–Dec) | 16 | ₹398,700 |
| **2026** (Jan–Mar YTD) | 4 | ₹117,200 |

- Peak monthly revenue occurred in **January 2025 (₹87,400)**, **May 2025 (₹59,500)**, **February 2026 (₹57,500)**, and **September 2025 (₹57,000)**.

---

## SQL & Database Engineering Skills Demonstrated

| Area | Implementation in Repo |
| --- | --- |
| **Relational Modeling** | 5 normalized tables with PKs, FKs, `UNIQUE`, `NOT NULL`, and `CHECK` constraints |
| **Data Quality Checks** | Table row-count audit (`UNION ALL`), duplicate email check (`HAVING`), and NULL validation |
| **Core Analytics** | Multi-table `JOIN`s, `LEFT JOIN` anti-join for inactive customers, `DATE_FORMAT()` time-series trends, subqueries for AOV |
| **Advanced SQL** | Common Table Expressions (`WITH CustomerSales`), window functions (`DENSE_RANK() OVER`), `CASE WHEN` segmentation |
| **Reporting Layer** | Reusable `Sales_Summary` `VIEW` abstracting clean, revenue-recognized orders |
| **Query Optimization** | 5 targeted indexes (`idx_orders_customer`, `idx_orders_date`, `idx_orders_status`, `idx_order_items_product`, `idx_payments_status`) + `EXPLAIN` execution-plan inspection |
| **Stored Procedure** | Parameterized `Get_Sales_By_Date(start_date, end_date)` monthly revenue reporter |
| **Triggers** | `Check_Product_Stock` (`BEFORE INSERT`, raises `SIGNAL SQLSTATE '45000'` if stock is insufficient) and `Update_Product_Stock` (`AFTER INSERT`, decrements inventory automatically) |
| **ACID Transactions** | `START TRANSACTION ... COMMIT` inserting an order, line item, and payment atomically via `LAST_INSERT_ID()` |

---

## Project Structure

```text
.
├── E-Commerce Sales & Customer Analytics Using MySQL.sql   # Complete single-file script (end-to-end)
├── sql/
│   ├── 01_schema.sql                                       # Database & 5 normalized tables + constraints
│   ├── 02_seed_data.sql                                    # Sample dataset (123 records across 5 tables)
│   ├── 03_data_quality_checks.sql                          # Record counts, duplicate & NULL validation
│   ├── 04_analytics_queries.sql                            # KPIs, trends, CTEs, DENSE_RANK & segmentation
│   └── 05_views_indexes_automation.sql                     # View, indexes, EXPLAIN, procedure, triggers & ACID tx
├── .gitignore
└── README.md                                               # Documentation, ERD & verified insights
```

---

## How to Run Locally

**Prerequisites:** **MySQL 8.0+** (required for `CHECK` constraints, CTEs, and window functions).

### Option A — Run the Complete Script (One Command)
```bash
git clone https://github.com/richiupadhyay2002-maker/E-Commerce-Sales-Customer-Analytics-Using-MySQL.git
cd E-Commerce-Sales-Customer-Analytics-Using-MySQL
mysql -u root -p < "E-Commerce Sales & Customer Analytics Using MySQL.sql"
```

### Option B — Run Step by Step (Modular)
```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_seed_data.sql
mysql -u root -p < sql/03_data_quality_checks.sql
mysql -u root -p < sql/04_analytics_queries.sql
mysql -u root -p < sql/05_views_indexes_automation.sql
```

You can also open any `.sql` file directly in **MySQL Workbench**, **DBeaver**, or **VS Code** and execute it statement by statement.

> **Note:** `sql/05_views_indexes_automation.sql` ends with a sample `START TRANSACTION ... COMMIT` that adds one live order (2 units of `Novel Book`, `₹1,000` UPI payment) and triggers automatic stock deduction. Run it after inspecting the baseline 25-order analytics if you want to compare pre- and post-transaction stock counts.

---

## Potential Next Steps

- Add a **Power BI / Tableau dashboard** connected directly to `Sales_Summary` and `Get_Sales_By_Date` for visual executive reporting.
- Extend analytics with **RFM scoring** (`NTILE(4)`), **monthly cohort retention**, and **MoM revenue growth (`LAG()`)**.
- Add **city/state performance** and **payment failure retry** analysis queries.

---

## Author

**Richi Upadhyay**
- GitHub: [@richiupadhyay2002-maker](https://github.com/richiupadhyay2002-maker)
- Interested in Data Analytics, SQL, MySQL, Business Intelligence, and Power BI
- *Add your LinkedIn / Portfolio links here*
