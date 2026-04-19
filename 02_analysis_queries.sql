-- 1. Regional sales and profit performance
SELECT
    region,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit_amount), 2) AS total_profit,
    ROUND(SUM(profit_amount) * 100.0 / NULLIF(SUM(sales_amount), 0), 2) AS profit_margin_pct
FROM orders
GROUP BY region
ORDER BY total_sales DESC;

-- 2. Monthly sales trend
SELECT
    order_year,
    order_month,
    ROUND(SUM(sales_amount), 2) AS monthly_sales,
    ROUND(SUM(profit_amount), 2) AS monthly_profit
FROM orders
GROUP BY order_year, order_month
ORDER BY order_year, order_month;

-- 3. Category and subcategory performance
SELECT
    p.category,
    p.subcategory,
    ROUND(SUM(o.sales_amount), 2) AS total_sales,
    ROUND(SUM(o.profit_amount), 2) AS total_profit,
    ROUND(SUM(o.profit_amount) * 100.0 / NULLIF(SUM(o.sales_amount), 0), 2) AS profit_margin_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category, p.subcategory
ORDER BY total_profit DESC;

-- 4. Customer segment contribution
SELECT
    c.segment,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.sales_amount), 2) AS total_sales,
    ROUND(AVG(o.sales_amount), 2) AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_sales DESC;

-- 5. Repeat customers ranked by lifetime value
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.sales_amount), 2) AS lifetime_value,
    ROUND(SUM(o.profit_amount), 2) AS lifetime_profit
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
HAVING COUNT(o.order_id) >= 5
ORDER BY lifetime_value DESC;

-- 6. Discount band analysis
SELECT
    CASE
        WHEN discount_pct = 0 THEN 'No Discount'
        WHEN discount_pct <= 0.05 THEN '0-5%'
        WHEN discount_pct <= 0.10 THEN '6-10%'
        WHEN discount_pct <= 0.15 THEN '11-15%'
        ELSE '16%+'
    END AS discount_band,
    COUNT(*) AS order_count,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit_amount), 2) AS total_profit,
    ROUND(AVG(profit_amount), 2) AS avg_profit_per_order
FROM orders
GROUP BY
    CASE
        WHEN discount_pct = 0 THEN 'No Discount'
        WHEN discount_pct <= 0.05 THEN '0-5%'
        WHEN discount_pct <= 0.10 THEN '6-10%'
        WHEN discount_pct <= 0.15 THEN '11-15%'
        ELSE '16%+'
    END
ORDER BY order_count DESC;

-- 7. Channel performance
SELECT
    sales_channel,
    COUNT(*) AS order_count,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit_amount), 2) AS total_profit,
    ROUND(AVG(ship_days), 2) AS avg_ship_days
FROM orders
GROUP BY sales_channel
ORDER BY total_sales DESC;

-- 8. Return analysis by category
SELECT
    p.category,
    COUNT(*) AS order_count,
    SUM(CASE WHEN o.returned_flag = 'Yes' THEN 1 ELSE 0 END) AS returned_orders,
    ROUND(SUM(CASE WHEN o.returned_flag = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS return_rate_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY return_rate_pct DESC;

-- 9. Shipping performance by region
SELECT
    region,
    ROUND(AVG(ship_days), 2) AS avg_ship_days,
    SUM(CASE WHEN ship_days >= 5 THEN 1 ELSE 0 END) AS delayed_orders
FROM orders
GROUP BY region
ORDER BY avg_ship_days DESC;

-- 10. Underperforming products
SELECT
    p.product_name,
    p.category,
    ROUND(SUM(o.sales_amount), 2) AS total_sales,
    ROUND(SUM(o.profit_amount), 2) AS total_profit,
    ROUND(AVG(o.discount_pct) * 100, 2) AS avg_discount_pct,
    ROUND(SUM(CASE WHEN o.returned_flag = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS return_rate_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY total_profit ASC, return_rate_pct DESC;
