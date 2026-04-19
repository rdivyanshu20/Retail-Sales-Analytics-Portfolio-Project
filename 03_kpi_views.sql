CREATE VIEW vw_sales_summary AS
SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit_amount), 2) AS total_profit,
    ROUND(SUM(profit_amount) * 100.0 / NULLIF(SUM(sales_amount), 0), 2) AS profit_margin_pct,
    ROUND(AVG(sales_amount), 2) AS avg_order_value,
    ROUND(AVG(ship_days), 2) AS avg_ship_days
FROM orders;

CREATE VIEW vw_region_kpis AS
SELECT
    region,
    COUNT(*) AS total_orders,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit_amount), 2) AS total_profit,
    ROUND(SUM(profit_amount) * 100.0 / NULLIF(SUM(sales_amount), 0), 2) AS profit_margin_pct,
    ROUND(SUM(CASE WHEN returned_flag = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS return_rate_pct
FROM orders
GROUP BY region;

CREATE VIEW vw_customer_value AS
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    c.city,
    c.region,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.sales_amount), 2) AS lifetime_value,
    ROUND(SUM(o.profit_amount), 2) AS lifetime_profit,
    ROUND(AVG(o.sales_amount), 2) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment, c.city, c.region;

CREATE VIEW vw_product_margin AS
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.sales_amount), 2) AS total_sales,
    ROUND(SUM(o.profit_amount), 2) AS total_profit,
    ROUND(AVG(o.discount_pct) * 100, 2) AS avg_discount_pct,
    ROUND(SUM(CASE WHEN o.returned_flag = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS return_rate_pct
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.product_id, p.product_name, p.category, p.subcategory;
