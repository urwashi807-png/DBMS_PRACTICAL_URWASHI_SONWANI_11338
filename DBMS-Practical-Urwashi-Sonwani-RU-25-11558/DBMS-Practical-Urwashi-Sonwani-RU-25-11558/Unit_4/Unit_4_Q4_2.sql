-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 4
-- Question Number: 4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF
-- Platform: PostgreSQL

-- Original relation:
-- ORDER_LINE(Order_ID, Order_Date, Customer_ID, Customer_Name, Customer_City,
--            Product_ID, Product_Name, Unit_Price, Quantity)
-- Assumed dependencies:
-- Order_ID -> Order_Date, Customer_ID
-- Customer_ID -> Customer_Name, Customer_City
-- Product_ID -> Product_Name, Unit_Price
-- (Order_ID, Product_ID) -> Quantity
-- Candidate key: (Order_ID, Product_ID).

DROP TABLE IF EXISTS order_line, order_item, product, customer_order, customer CASCADE;

CREATE TABLE order_line (
    order_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    customer_id INTEGER NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    customer_city VARCHAR(80) NOT NULL,
    product_id INTEGER NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    PRIMARY KEY(order_id, product_id)
);

INSERT INTO order_line VALUES
(1,'2026-12-01',10,'Asha','Durg',101,'Keyboard',850,1),
(1,'2026-12-01',10,'Asha','Durg',102,'Mouse',350,2),
(2,'2026-12-02',11,'Dev','Bhilai',101,'Keyboard',850,1);

-- Anomalies in the unnormalized combined table:
-- Update: customer city/name repeated across multiple order rows.
-- Insertion: a customer or product cannot easily be stored without an order.
-- Deletion: deleting the only order row for a product may remove product details.

-- Decomposition (3NF/BCNF under the stated dependencies).
CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_city VARCHAR(80) NOT NULL
);
CREATE TABLE product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);
CREATE TABLE customer_order (
    order_id INTEGER PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id)
);
CREATE TABLE order_item (
    order_id INTEGER NOT NULL REFERENCES customer_order(order_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES product(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    PRIMARY KEY(order_id, product_id)
);

INSERT INTO customer VALUES (10,'Asha','Durg'),(11,'Dev','Bhilai');
INSERT INTO product VALUES (101,'Keyboard',850),(102,'Mouse',350);
INSERT INTO customer_order VALUES (1,'2026-12-01',10),(2,'2026-12-02',11);
INSERT INTO order_item VALUES (1,101,1),(1,102,2),(2,101,1);

-- 1NF: all values are atomic and each row has a unique key.
-- 2NF: remove partial dependencies on part of composite key:
--      customer/order attributes depend on Order_ID; product details on Product_ID.
-- 3NF: remove transitive dependencies by placing customer and product details
--      in their own relations.
-- BCNF: in each decomposed relation, every non-trivial determinant is a
--      candidate key under the listed dependencies.
-- Lossless join: Order_Item joins to Customer_Order and Product using keys.
-- Dependency preservation: each listed dependency is enforceable within
--      its corresponding decomposed table.

SELECT co.order_id, co.order_date, c.customer_name, p.product_name,
       p.unit_price, oi.quantity, p.unit_price * oi.quantity AS line_total
FROM customer_order co
JOIN customer c ON c.customer_id = co.customer_id
JOIN order_item oi ON oi.order_id = co.order_id
JOIN product p ON p.product_id = oi.product_id
ORDER BY co.order_id, p.product_id;
