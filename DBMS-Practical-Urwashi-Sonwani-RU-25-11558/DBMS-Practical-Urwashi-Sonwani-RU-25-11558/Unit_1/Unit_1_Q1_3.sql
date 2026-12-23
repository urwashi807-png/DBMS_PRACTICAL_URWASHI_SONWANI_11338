-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 1
-- Question Number: 1.3
-- Practical Title: DBMS Selection & Data Management Case Study
-- Platform: PostgreSQL

-- High-level relational structure for an online store.
DROP TABLE IF EXISTS payment, order_item, customer_order, product, customer CASCADE;

CREATE TABLE customer (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(15)
);

CREATE TABLE product (
    product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category VARCHAR(60),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);

CREATE TABLE customer_order (
    order_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    order_status VARCHAR(20) NOT NULL DEFAULT 'Placed'
);

CREATE TABLE order_item (
    order_id INTEGER NOT NULL REFERENCES customer_order(order_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES product(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    sale_price NUMERIC(10,2) NOT NULL CHECK (sale_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE payment (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES customer_order(order_id),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_method VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL
);

INSERT INTO customer(customer_name,email,phone) VALUES
('Riya Singh','riya@example.com','9000000101'),
('Kabir Das','kabir@example.com','9000000102');

INSERT INTO product(product_name,category,unit_price,stock_quantity) VALUES
('Keyboard','Electronics',850,20),
('Notebook','Stationery',60,100);

INSERT INTO customer_order(customer_id,order_date,order_status) VALUES
(1,'2026-12-01','Delivered'),
(2,'2026-12-03','Placed');

INSERT INTO order_item VALUES (1,1,1,850),(1,2,2,60),(2,2,3,60);
INSERT INTO payment(order_id,amount,payment_method,payment_status) VALUES
(1,970,'UPI','Paid'),(2,180,'Card','Pending');

-- Operational data: actual customers, products, orders and payments.
-- Metadata: descriptions of columns, data types, constraints and indexes.
-- Schema information: CREATE TABLE definitions and relationships.

-- Find total value of each order.
SELECT o.order_id, c.customer_name,
       SUM(oi.quantity * oi.sale_price) AS order_total
FROM customer_order o
JOIN customer c ON c.customer_id = o.customer_id
JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY o.order_id, c.customer_name
ORDER BY o.order_id;

-- Analysis: separate files can cause duplicated customer/product details,
-- inconsistent updates, weak access control and simultaneous-update conflicts.
-- A relational DBMS such as PostgreSQL is suitable because it provides
-- constraints, transactions, user privileges, indexing and backup/recovery.
