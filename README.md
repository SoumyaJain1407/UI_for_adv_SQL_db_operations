# Inventory Management Dashboard

A Streamlit-based inventory and supply chain management application backed by MySQL. The dashboard provides an overview of inventory metrics and supports common product and reorder operations through a simple user interface.

## Overview

This project connects a Python application to a MySQL database and provides two main sections:

- **Basic Information** — displays inventory and supplier metrics, supplier contact details, product stock information, and products that need replenishment.
- **Operational Tasks** — provides workflows for adding products, viewing product history, placing reorders, and receiving reorders.

## Features

### Dashboard and inventory insights

The Basic Information section displays:

- Total suppliers
- Total products
- Number of product categories
- Sales value over the last three months
- Restock value over the last three months
- Products below their reorder level that do not have a pending reorder

It also displays supplier contact details, products with supplier and stock information, and products requiring reorder.

### Operational tasks

| Task | Description |
|---|---|
| Add New Product | Add a product with its category, price, opening stock, reorder level, and supplier. |
| Product History | View the recorded shipment and stock-entry history for a selected product. |
| Place Reorder | Create a reorder for a selected product and specify the required quantity. |
| Receive Reorder | Mark a reorder as received through the database operation. |

## Technology Stack

- **Python** — application logic
- **Streamlit** — interactive dashboard
- **Pandas** — tabular data display and processing
- **MySQL** — relational database
- **mysql-connector-python** — Python-to-MySQL connectivity
- **SQL** — queries, tables, views, and stored procedures

## Project Structure

```text
UI_for_adv_SQL_db_operations/
│
├── main.py                 # Streamlit application and user interface
├── db_func.py              # MySQL connection and database operations
├── schemas.sql             # Database table definitions
├── app.sql                 # SQL queries, views, and stored procedures
├── problem_statement.txt   # Project problem statement
├── requirements.txt        # Python dependencies
└── README.md               # Project documentation
```

## Prerequisites

Before running the application, ensure that you have:

- Python 3.13 (or a compatible Python version)
- MySQL Server installed and running
- MySQL Workbench (recommended for executing the SQL scripts)
- Git installed

## Installation and Setup

### 1. Clone the repository

```bash
git clone https://github.com/SoumyaJain1407/UI_for_adv_SQL_db_operations.git
cd UI_for_adv_SQL_db_operations
```

### 2. Create and activate a virtual environment (recommended)

On macOS/Linux:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

On Windows:

```bash
python -m venv .venv
.venv\Scripts\activate
```

### 3. Install dependencies

```bash
python -m pip install --upgrade pip
pip install -r requirements.txt
```

## Database Configuration

### 1. Start MySQL Server

Make sure your local MySQL Server is running and that you can connect to it using MySQL Workbench or the MySQL command-line client.

### 2. Create the database and tables

Open `schemas.sql` in MySQL Workbench and execute the script. This file contains the database schema and table definitions used by the application.

If the schema script does not create the database on your setup, create the database named `project` before importing the schema:

```sql
CREATE DATABASE IF NOT EXISTS project;
USE project;
```

Select the `project` schema and execute the table definitions.

### 3. Load the SQL operations

Open `app.sql` in MySQL Workbench and execute the script against the `project` database. It contains the application's SQL queries, view definitions, and stored procedures used by the Python application.

Ensure the database objects have been created successfully before starting the dashboard.

### 4. Configure the database connection

The connection is defined in `db_func.py`, inside `connect_to_db()`. The application expects a local MySQL database named `project`.

Configure the connection using your own MySQL details:

- Host: your MySQL server host (commonly `localhost`)
- User: your MySQL username
- Password: your MySQL password
- Database: `project`

**Security:** Do not commit passwords or other credentials to GitHub. Keep local credentials out of version control. If credentials have already been pushed to a public repository, change the exposed password and update the local application configuration.

## Run the Application

From the project directory, with your virtual environment activated, run:

```bash
streamlit run main.py
```

Streamlit will start the application and provide a local URL in the terminal (typically `http://localhost:8501`). Open that URL in your browser.

## Application Workflow

1. Start the MySQL Server.
2. Confirm that the `project` database, required tables, view, and stored procedures are available.
3. Install the Python dependencies.
4. Run the Streamlit application.
5. Use the sidebar to switch between **Basic Information** and **Operational Task**.
6. Select an operational task and follow the prompts displayed in the dashboard.

## Database Components

The application uses the following core tables:

- `products`
- `suppliers`
- `reorders`
- `shipments`
- `stock_entries`

It also uses the `product_inventory_history` view and stored procedures such as `AddNewProductManualID` and `MarkReorderAsReceived`.

Refer to `schemas.sql` for table definitions and `app.sql` for the SQL operations and database objects.

## Troubleshooting

| Issue | What to check |
|---|---|
| MySQL connection error | Confirm that MySQL Server is running and the host, username, password, and database name are correct. |
| Unknown database `project` | Create the `project` database and execute the schema script. |
| Table or view not found | Verify that the schema and application SQL scripts were executed against the correct database. |
| Stored procedure not found | Re-run the relevant definitions in `app.sql` and confirm that the procedures exist in the `project` schema. |
| Missing Python module | Activate the correct virtual environment and run `pip install -r requirements.txt`. |
| Streamlit command not found | Run `python -m streamlit run main.py` from the project directory. |

## Future Improvements

Possible extensions include:

- Moving database credentials to environment variables.
- Adding stronger input validation and user-friendly database error handling.
- Adding authentication and role-based access.
- Improving inventory visualizations and reporting.
- Adding automated tests for database operations.

## License

No license has been specified for this repository. Contact the repository owner before reusing or redistributing the project.
