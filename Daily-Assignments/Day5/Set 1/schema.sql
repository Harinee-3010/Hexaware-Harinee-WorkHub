CREATE DATABASE retail_db;
USE retail_db;

CREATE TABLE category (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE supplier (
    supplier_id    INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name  VARCHAR(80) NOT NULL UNIQUE,
    supplier_phone VARCHAR(15) NOT NULL
);

CREATE TABLE warehouse (
    warehouse_id   INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE product (
    sku          VARCHAR(10)  PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id  INT NOT NULL,
    supplier_id  INT NOT NULL,
    status       VARCHAR(15)  NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_status CHECK (status IN ('Active', 'Discontinued')),
    CONSTRAINT fk_prod_cat FOREIGN KEY (category_id)
        REFERENCES category(category_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_prod_sup FOREIGN KEY (supplier_id)
        REFERENCES supplier(supplier_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE inventory (
    sku           VARCHAR(10) NOT NULL,
    warehouse_id  INT NOT NULL,
    quantity      INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 10,
    PRIMARY KEY (sku, warehouse_id),
    CONSTRAINT chk_qty     CHECK (quantity >= 0),
    CONSTRAINT chk_reorder CHECK (reorder_level >= 0),
    CONSTRAINT fk_inv_sku FOREIGN KEY (sku)
        REFERENCES product(sku) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_inv_wh FOREIGN KEY (warehouse_id)
        REFERENCES warehouse(warehouse_id) ON DELETE RESTRICT ON UPDATE CASCADE
);
