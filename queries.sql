-- =========================================================
-- Retail Sales Analysis — Practice Queries
-- Organized from basic to more advanced SQL concepts
-- =========================================================


-- 1. BASIC SELECT / FILTERING
-- ---------------------------------------------------------

-- All customers based in Paris
SELECT first_name, last_name, email, signup_date
FROM customers
WHERE city = 'Paris';

-- Products under $30, cheapest first
SELECT product_name, category, price
FROM products
WHERE price < 30
ORDER BY price ASC;


-- 2. AGGREGATE FUNCTIONS
-- ---------------------------------------------------------

-- Total number of orders and how many were completed vs. cancelled vs. pending
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status;

-- Average product price by category
SELECT category, ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category
ORDER BY avg_price DESC;


-- 3. GROUP BY / HAVING
-- ---------------------------------------------------------

-- Categories with an average price above $40
SELECT category, ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category
HAVING AVG(price) > 40;

-- Customers who have placed more than 2 orders
SELECT customer_id, COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 2;


-- 4. JOINS
-- ---------------------------------------------------------

-- Full order detail: customer name, order date, product, quantity, line total
SELECT
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_id,
    o.order_date,
    p.product_name,
    oi.quantity,
    ROUND(oi.quantity * oi.unit_price, 2) AS line_total
FROM orders o
JOIN customers c   ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
ORDER BY o.order_date;

-- Customers who have never placed an order (LEFT JOIN + IS NULL)
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


-- 5. REVENUE ANALYSIS
-- ---------------------------------------------------------

-- Total revenue by product category (completed orders only)
SELECT
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o   ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Top 5 customers by total spend
SELECT
    c.first_name || ' ' || c.last_name AS customer_name,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_spent
FROM customers c
JOIN orders o        ON c.customer_id = o.customer_id
JOIN order_items oi  ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 5;

-- Monthly revenue trend
SELECT
    strftime('%Y-%m', o.order_date) AS month,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY month
ORDER BY month;


-- 6. SUBQUERIES
-- ---------------------------------------------------------

-- Products that have never been ordered
SELECT product_name, category
FROM products
WHERE product_id NOT IN (SELECT DISTINCT product_id FROM order_items);

-- Customers who spent more than the average customer spend
SELECT customer_name, total_spent FROM (
    SELECT
        c.first_name || ' ' || c.last_name AS customer_name,
        SUM(oi.quantity * oi.unit_price) AS total_spent
    FROM customers c
    JOIN orders o       ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id
) AS customer_totals
WHERE total_spent > (
    SELECT AVG(spend) FROM (
        SELECT SUM(oi.quantity * oi.unit_price) AS spend
        FROM orders o
        JOIN order_items oi ON o.order_id = oi.order_id
        WHERE o.status = 'Completed'
        GROUP BY o.customer_id
    )
);


-- 7. CASE STATEMENTS
-- ---------------------------------------------------------

-- Segment customers by total spend into tiers
SELECT
    customer_name,
    total_spent,
    CASE
        WHEN total_spent >= 150 THEN 'High Value'
        WHEN total_spent >= 75  THEN 'Mid Value'
        ELSE 'Low Value'
    END AS customer_tier
FROM (
    SELECT
        c.first_name || ' ' || c.last_name AS customer_name,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_spent
    FROM customers c
    JOIN orders o       ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id
) AS spend_summary
ORDER BY total_spent DESC;


-- 8. WINDOW FUNCTIONS
-- ---------------------------------------------------------

-- Rank products by revenue within each category
SELECT
    category,
    product_name,
    revenue,
    RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rank_in_category
FROM (
    SELECT
        p.category,
        p.product_name,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o        ON oi.order_id = o.order_id
    WHERE o.status = 'Completed'
    GROUP BY p.product_id
) AS product_revenue;

-- Running total of monthly revenue
SELECT
    month,
    monthly_revenue,
    SUM(monthly_revenue) OVER (ORDER BY month) AS running_total
FROM (
    SELECT
        strftime('%Y-%m', o.order_date) AS month,
        SUM(oi.quantity * oi.unit_price) AS monthly_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY month
) AS monthly;
