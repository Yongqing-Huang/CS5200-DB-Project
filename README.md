# CS5200 — Online Shopping and Inventory Management System

## 1. Overview

A Northeastern University database course project for a grocery store. The customer portal covers shopping through checkout. The admin portal tracks goods from supplier purchase orders through warehouse receipt and customer fulfillment.


## 2. Database

`OnlineShoppingDB` has 24 tables and fictional, AI-assisted demo data. The catalog uses `ProductCatalogView`. The `CalculateCartTotal` procedure uses a cursor to total a cart, `BeforeInventoryUpdate` timestamps inventory changes, and `SearchCustomersByProduct` finds customers who ordered a product.

## 3. Project structure

| Location | Purpose |
|---|---|
| `app.py`, `config.py`, `backend/` | Flask entry point, configuration, database access, and API routes |
| `database/` | Schema, seed data, SQL routines, and initialization script |
| `templates/`, `static/` | Portal pages, shared styles, and JavaScript |
| `docs/`, `tests/` | API and frontend guides, plus integration tests |

## 4. System Functionality

### 4.1 Customer Portal

| Page | Corresponding File | Functionality |
|---|---|---|
| Product Catalog | `templates/customer/catalog.html` | Browse, search, and select products |
| Shopping Cart | `templates/customer/cart.html` | Add, remove, and update cart items |
| Checkout | `templates/customer/checkout.html` | Select payment and delivery methods and place orders |
| Order History | `templates/customer/orders.html` | View order details and statuses |

### 4.2 Admin Portal

| Page | Corresponding File | Functionality |
|---|---|---|
| Dashboard | `templates/admin/dashboard.html` | Display system overview |
| Product Management | `templates/admin/products.html` | Manage products, SKUs, and listings |
| Supplier Management | `templates/admin/suppliers.html` | Manage suppliers and supplier products |
| Purchase Orders | `templates/admin/purchases.html` | Create and manage purchase orders |
| Goods Receipt | `templates/admin/receipts.html` | Receive purchased goods into warehouses |
| Inventory | `templates/admin/inventory.html` | View and update inventory |
| Customer Orders | `templates/admin/orders.html` | View and manage customer orders |
| Shipments | `templates/admin/shipments.html` | Process deliveries and warehouse pickups |
| Customer Search | `templates/admin/customer_search.html` | Search customers by purchased product |

### 4.3 Shared Frontend Files

| Component | Corresponding File | Functionality |
|---|---|---|
| Home Page | `templates/index.html` | Select Customer Portal or Admin Portal |
| Base Template | `templates/base.html` | Provide shared layout and navigation |
| Stylesheet | `static/css/style.css` | Provide basic website styling |
| Customer JavaScript | `static/js/customer.js` | Handle customer interactions and API requests |
| Admin JavaScript | `static/js/admin.js` | Handle admin interactions and API requests |

## 5. Installation and initialization

1. Install Git, Python 3.10+, MySQL 8.0+, and the `mysql` command-line client. Start the MySQL server.
2. Clone the repository and enter the project directory.

   ```bash
   git clone https://github.com/Yongqing-Huang/CS5200-DB-Project.git
   cd CS5200-DB-Project
   ```

3. Set `DB_HOST`, `DB_PORT`, `DB_USER`, and `DB_PASSWORD` in the project-root `.env`, one `KEY=value` per line. Use the port your MySQL server listens on. Keep credentials out of Git.
4. From the project root, run the initializer. **It drops and recreates `OnlineShoppingDB`, deleting its existing data.**

   ```bash
   bash database/init_db.sh
   ```

   The script creates the tables, loads the seed data, then installs the catalog view, cart-total procedure, inventory trigger, and customer-search procedure in that order.

5. Once the Flask entry point and dependency list are implemented, start the web app from the project root.

   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   python app.py
   ```

## 6. Team responsibilities

- **Backend** owns the Flask routes, SQL queries, transactions, and API documentation.
- **Frontend** owns the page templates, forms, navigation, and API calls.
- **Both** test the shopping and fulfillment flows together and prepare the demo.

## 7. Git workflow

**All changes must go through a development branch and a pull request before merging into `main`.**

1. Start from the latest `main` and create a branch for your change. For example:

   ```bash
   git switch main
   git pull --ff-only origin main
   git switch -c frontend/product-catalog
   ```

2. Make and test the change on that branch. Stage the files you changed, commit, and push. For the catalog example:

   ```bash
   git add templates/customer/catalog.html
   git commit -m "Add product catalog page"
   git push -u origin HEAD
   ```

3. Open a pull request from your branch into `main`. Review the diff, resolve any conflicts on the branch, and merge through the pull request.


## 8. Open the Web App
After starting Flask with python app.py, open http://127.0.0.1:5000 in a browser on the same computer. From the home page, select Customer Portal or Admin Portal.

If Flask displays a different port in the terminal, use the URL it prints.