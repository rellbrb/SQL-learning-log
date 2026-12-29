/*1. Warm up
 * 
 * Show every customer and how many orders they have placed, including anyone with none.
 * Check: you should get 4 rows. Look carefully at Dev's number. 
 */

SELECT c.name, COUNT(o.customer_id) AS no_orders
FROM customers c
LEFT JOIN orders o 
	ON c.customer_id = o.customer_id
GROUP BY c.name;

/*2. Middle
 * 
 * Show total item sales (qty * unit_price) for each city, highest first. Include every city, even one with no sales.
 * Check: you should get 3 rows. NULL is fine for a city with no sales. 
*/

SELECT c.city, SUM(oi.qty * oi.unit_price) AS total_item_sales    
FROM customers c  
LEFT JOIN orders o
	ON o.customer_id = c.customer_id
LEFT JOIN order_items oi 
	ON o.order_id  = oi.order_id
GROUP BY c.city 
ORDER BY total_item_sales DESC;

/*3. Stretch
 * Show one row per customer with their total item sales and their total delivery fees, including customers with no orders.
 * Check: you should get 4 rows, and the fees column should add up to £23.
*/

SELECT c.name , SUM(oi.item_sales) AS total_item_sales, SUM(o.delivery_fee) AS total_delivery_fees     
FROM customers c
LEFT JOIN orders o
	ON o.customer_id = c.customer_id
LEFT JOIN (
	SELECT order_id, SUM(qty * unit_price) AS item_sales
	FROM order_items 
	GROUP BY order_id) oi 
	ON o.order_id  = oi.order_id
GROUP BY c.name   
ORDER BY total_item_sales DESC;
