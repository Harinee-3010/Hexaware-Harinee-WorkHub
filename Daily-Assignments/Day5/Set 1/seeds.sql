
USE retail_db;

INSERT INTO category (category_name) VALUES
('Electronics'),('Books'),('Toys'),('Fashion'),('Grocery'),
('Beauty'),('Sports'),('Furniture'),('Appliances'),('Stationery');

INSERT INTO supplier (supplier_name, supplier_phone) VALUES
('TechSource Pvt Ltd','9000000000'),('BookWorld Traders','9840011111'),
('FunToys India','9840022222'),('StyleHub Apparel','9840033333'),
('FreshFarm Foods','9840044444'),('GlowCare Beauty','9840055555'),
('ProSports Gear','9840066666'),('HomeNest Furniture','9840077777'),
('KitchenKing Appliances','9840088888'),('PaperPlus Stationers','9840099999');

INSERT INTO warehouse (warehouse_name) VALUES
('Chennai'),('Bengaluru'),('Hyderabad'),('Mumbai'),('Delhi'),
('Kolkata'),('Pune'),('Ahmedabad'),('Jaipur'),('Kochi');

INSERT INTO product (sku, product_name, category_id, supplier_id, status) VALUES
('SKU001','Wireless Mouse',1,1,'Active'),
('SKU002','Python Cookbook',2,2,'Active'),
('SKU003','Building Blocks Set',3,3,'Active'),
('SKU004','Cotton T-Shirt',4,4,'Active'),
('SKU005','Basmati Rice 5kg',5,5,'Active'),
('SKU006','Face Wash',6,6,'Active'),
('SKU007','Cricket Bat',7,7,'Active'),
('SKU008','Office Chair',8,8,'Active'),
('SKU009','Mixer Grinder',9,9,'Active'),
('SKU010','Ball Pen Pack',10,10,'Active'),
('SKU011','Old Keyboard',1,1,'Discontinued'),
('SKU012','Old Notebook',10,10,'Discontinued');

INSERT INTO inventory (sku, warehouse_id, quantity, reorder_level) VALUES
('SKU001',1,150,20),('SKU002',2,80,15),('SKU003',3,60,10),('SKU004',4,200,30),
('SKU005',5,500,100),('SKU006',6,120,25),('SKU007',7,40,10),('SKU008',8,25,5),
('SKU009',9,70,15),('SKU010',10,300,50),('SKU011',1,10,5),('SKU012',10,5,5);

SELECT 'category' AS tbl, COUNT(*) AS rows_count FROM category UNION ALL
SELECT 'supplier', COUNT(*) FROM supplier UNION ALL
SELECT 'warehouse', COUNT(*) FROM warehouse UNION ALL
SELECT 'product', COUNT(*) FROM product UNION ALL
SELECT 'inventory', COUNT(*) FROM inventory;


INSERT INTO product VALUES ('SKU001','Duplicate Mouse',1,1,'Active');

INSERT INTO product VALUES ('SKU099','Ghost Product',99,1,'Active');

INSERT INTO inventory (sku, warehouse_id, quantity) VALUES ('SKU002',1,-5);

INSERT INTO product VALUES ('SKU098',NULL,1,1,'Active');

SET SQL_SAFE_UPDATES = 0;  

SELECT supplier_id, supplier_name, supplier_phone FROM supplier WHERE supplier_id = 1;  
UPDATE supplier SET supplier_phone = '9840012345' WHERE supplier_id = 1;
SELECT supplier_id, supplier_name, supplier_phone FROM supplier WHERE supplier_id = 1; 

SELECT sku, product_name, status FROM product WHERE status = 'Discontinued';             
SELECT COUNT(*) AS inventory_rows FROM inventory;                                       
DELETE FROM product WHERE status = 'Discontinued';
SELECT sku, product_name, status FROM product WHERE status = 'Discontinued';           
SELECT COUNT(*) AS inventory_rows FROM inventory;
