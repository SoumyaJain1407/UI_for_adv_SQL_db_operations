SELECT * FROM products;
SELECT * FROM reorders;
SELECT * FROM shipments;
SELECT * FROM stock_entries;
SELECT * FROM suppliers;

SELECT COUNT(*) AS total_suppliers FROM suppliers;
SELECT COUNT(*) AS total_products FROM products;
SELECT COUNT(distinct category) AS total_categories FROM products;

SELECT ROUND(sum(abs(se.change_quantity)*p.price),2) AS total_sales_value_in_last_3_months
FROM stock_entries AS se
JOIN products p
on p.product_id= se.product_id
WHERE se.change_type="sale"
AND
se.entry_date>=
(
    SELECT DATE_SUB(max(entry_date),interval 3 MONTH) FROM stock_entries
);

SELECT ROUND(sum(abs(se.change_quantity)*p.price),2) AS total_restock_value_in_last_3_months
FROM stock_entries AS se
JOIN products p
on p.product_id= se.product_id
WHERE se.change_type="Restock"
AND
se.entry_date>=
(
    SELECT DATE_SUB(max(entry_date),interval 3 MONTH) FROM stock_entries
);

SELECT COUNT(*) FROM products AS p WHERE p.stock_quantity<p.reorder_level
AND product_id NOT IN
(
    SELECT DISTINCT product_id FROM reorders WHERE status ="pending"
);
