-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 3
-- Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries & Aggregates
-- Platform: PostgreSQL

DROP TABLE IF EXISTS order_item, orders, product, customer CASCADE;

CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(80)
);
CREATE TABLE product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(60) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    order_date DATE NOT NULL
);
CREATE TABLE order_item (
    order_id INTEGER REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INTEGER REFERENCES product(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    sale_price NUMERIC(10,2) NOT NULL CHECK (sale_price >= 0),
    PRIMARY KEY(order_id, product_id)
);

INSERT INTO customer VALUES
(1,'Aarav','Durg'),(2,'Meera','Bhilai'),(3,'Kabir','Raipur'),(4,'Isha','Durg');
INSERT INTO product VALUES
(101,'Keyboard','Electronics',900),(102,'Mouse','Electronics',400),
(103,'Notebook','Stationery',50),(104,'Bottle','Lifestyle',250),
(105,'Headphones','Electronics',1500);
INSERT INTO orders VALUES
(1001,1,'2026-10-05'),(1002,1,'2026-11-12'),(1003,2,'2026-11-20'),
(1004,3,'2026-12-02'),(1005,4,'2026-12-10');
INSERT INTO order_item VALUES
(1001,101,1,850),(1001,102,2,350),(1002,103,5,45),
(1003,104,2,230),(1004,101,1,900),(1004,103,10,50);

-- 1. Customer-wise order totals (INNER JOIN + GROUP BY).
SELECT c.customer_id, c.customer_name,
       COALESCE(SUM(oi.quantity * oi.sale_price),0) AS total_spent
FROM customer c
LEFT JOIN orders o ON o.customer_id = c.customer_id
LEFT JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY c.customer_id;

-- 2. Products never ordered (LEFT JOIN).
SELECT p.product_id, p.product_name
FROM product p LEFT JOIN order_item oi ON oi.product_id = p.product_id
WHERE oi.product_id IS NULL;

-- 3. Highest-value order.
SELECT o.order_id, SUM(oi.quantity * oi.sale_price) AS order_value
FROM orders o JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY o.order_id
ORDER BY order_value DESC
LIMIT 1;

-- 4. Monthly revenue.
SELECT DATE_TRUNC('month',o.order_date)::date AS revenue_month,
       SUM(oi.quantity * oi.sale_price) AS revenue
FROM orders o JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY DATE_TRUNC('month',o.order_date)
ORDER BY revenue_month;

-- 5. Category-wise sales (HAVING).
SELECT p.category, SUM(oi.quantity * oi.sale_price) AS category_sales
FROM product p JOIN order_item oi ON oi.product_id = p.product_id
GROUP BY p.category
HAVING SUM(oi.quantity * oi.sale_price) > 0
ORDER BY category_sales DESC;

-- 6. Customers spending above the average customer spend (subquery).
WITH customer_totals AS (
    SELECT c.customer_id, c.customer_name,
           COALESCE(SUM(oi.quantity * oi.sale_price),0) AS total_spent
    FROM customer c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    LEFT JOIN order_item oi ON oi.order_id = o.order_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT * FROM customer_totals
WHERE total_spent > (SELECT AVG(total_spent) FROM customer_totals);

-- 7. Correlated subquery: customers who have at least one order.
SELECT c.customer_id, c.customer_name
FROM customer c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);

-- 8. Non-correlated subquery: products priced above average.
SELECT product_id, product_name, unit_price
FROM product
WHERE unit_price > (SELECT AVG(unit_price) FROM product);
