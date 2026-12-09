use project;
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

SELECT supplier_name, contact_name, email, phone FROM suppliers;

SELECT p.product_name, s.supplier_name, p.stock_quantity, p.reorder_level
FROM products AS p
join suppliers s on p.supplier_id = s.supplier_id
order by p.product_name ASC;

select product_id, product_name, stock_quantity, reorder_level from products where stock_quantity<reorder_level;

DROP PROCEDURE IF EXISTS AddNewProductManualID;

DELIMITER $$

CREATE PROCEDURE AddNewProductManualID(
    IN p_name VARCHAR(255),
    IN p_category VARCHAR(100),
    IN p_price DECIMAL(10,2),
    IN p_stock INT,
    IN p_reorder INT,
    IN p_supplier INT
)
BEGIN
    DECLARE new_prod_id INT;
    DECLARE new_shipment_id INT;
    DECLARE new_entry_id INT;

    SELECT COALESCE(MAX(product_id), 0) + 1
    INTO new_prod_id
    FROM products;

    INSERT INTO products(
        product_id, product_name, category, price,
        stock_quantity, reorder_level, supplier_id
    )
    VALUES(
        new_prod_id, p_name, p_category, p_price,
        p_stock, p_reorder, p_supplier
    );

    SELECT COALESCE(MAX(shipment_id), 0) + 1
    INTO new_shipment_id
    FROM shipments;

    INSERT INTO shipments(
        shipment_id, product_id, supplier_id,
        quantity_received, shipment_date
    )
    VALUES(
        new_shipment_id, new_prod_id, p_supplier,
        p_stock, CURDATE()
    );

    SELECT COALESCE(MAX(entry_id), 0) + 1
    INTO new_entry_id
    FROM stock_entries;

    INSERT INTO stock_entries(
        entry_id, product_id, change_quantity,
        change_type, entry_date
    )
    VALUES(
        new_entry_id, new_prod_id, p_stock,
        'Restock', CURDATE()
    );

END $$

DELIMITER ;

CREATE OR REPLACE VIEW product_inventory_history AS
SELECT 
pih.product_id,
pih.record_type,
pih.record_date,
pih.quantity,
pih.change_type,
pih.supplier_id 
FROM
(
SELECT product_id,"Shipment" AS record_type,
shipment_date AS record_date,
quantity_received AS Quantity,
NULL change_type,supplier_id
FROM shipments

UNION ALL

SELECT
product_id,"Stock Entry" AS record_type,
entry_date AS record_date,
change_quantity AS quantity,
change_type,
NULL supplier_id
FROM stock_entries
)pih

JOIN products pr ON pr.product_id= pih.product_id;


INSERT INTO reorders(reorder_id, product_id, reorder_quantity, reorder_date, status)
SELECT MAX(reorder_id)+1, 101, 202, CURDATE(),"ordered" FROM reorders;



DELIMITER $$

DROP PROCEDURE IF EXISTS MarkReorderAsReceived$$

CREATE PROCEDURE MarkReorderAsReceived(IN in_reorder_id INT)
BEGIN
    DECLARE v_product_id INT;
    DECLARE qty INT;
    DECLARE sup_id INT;
    DECLARE new_shipment_id INT;
    DECLARE new_entry_id INT;

    START TRANSACTION;

    SELECT product_id, reorder_quantity
    INTO v_product_id, qty
    FROM reorders
    WHERE reorder_id = in_reorder_id;

    SELECT supplier_id
    INTO sup_id
    FROM products
    WHERE product_id = v_product_id;

    UPDATE reorders
    SET status = 'received'
    WHERE reorder_id = in_reorder_id;

    UPDATE products
    SET stock_quantity = stock_quantity + qty
    WHERE product_id = v_product_id;

    SELECT MAX(shipment_id)+1 INTO new_shipment_id
    FROM shipments;

    INSERT INTO shipments
    (shipment_id, product_id, supplier_id, quantity_received, shipment_date)
    VALUES (new_shipment_id, v_product_id, sup_id, qty, CURDATE());

    SELECT MAX(entry_id)+1 INTO new_entry_id
    FROM stock_entries;

    INSERT INTO stock_entries
    (entry_id, product_id, change_quantity, change_type, entry_date)
    VALUES (new_entry_id, v_product_id, qty, 'Restock', CURDATE());

    COMMIT;
END$$

DELIMITER ;




















