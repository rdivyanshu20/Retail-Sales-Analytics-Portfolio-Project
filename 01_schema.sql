CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    city VARCHAR(50),
    state VARCHAR(50),
    region VARCHAR(20),
    join_date DATE
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    base_price DECIMAL(10, 2)
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    order_date DATE,
    ship_date DATE,
    order_year INTEGER,
    order_month INTEGER,
    order_quarter VARCHAR(5),
    customer_id INTEGER,
    product_id INTEGER,
    region VARCHAR(20),
    sales_channel VARCHAR(20),
    payment_mode VARCHAR(30),
    quantity INTEGER,
    unit_price DECIMAL(10, 2),
    discount_pct DECIMAL(5, 2),
    gross_sales_amount DECIMAL(12, 2),
    sales_amount DECIMAL(12, 2),
    cost_amount DECIMAL(12, 2),
    profit_amount DECIMAL(12, 2),
    ship_days INTEGER,
    returned_flag VARCHAR(5),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
