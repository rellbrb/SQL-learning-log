-- Lesson 1: Joins and grain
-- Creates the practice tables for a small coffee shop.
-- Safe to rerun: it drops the three lesson tables and rebuilds them.

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (customer_id INTEGER, name TEXT, city TEXT);
CREATE TABLE orders (order_id INTEGER, customer_id INTEGER, order_date TEXT, delivery_fee INTEGER);
CREATE TABLE order_items (order_id INTEGER, product TEXT, qty INTEGER, unit_price INTEGER);

INSERT INTO customers VALUES
 (1,'Amara','London'),(2,'Ben','Leeds'),(3,'Chloe','London'),(4,'Dev','Bristol');

INSERT INTO orders VALUES
 (101,1,'2026-12-01',5),(102,1,'2026-12-08',5),(103,2,'2026-12-10',3),
 (104,3,'2026-12-15',4),(105,3,'2026-12-20',6);

INSERT INTO order_items VALUES
 (101,'Beans',2,10),(101,'Mug',1,8),(101,'Filter',3,2),(102,'Beans',1,10),
 (103,'Mug',2,8),(103,'Grinder',1,40),(104,'Beans',3,10);
