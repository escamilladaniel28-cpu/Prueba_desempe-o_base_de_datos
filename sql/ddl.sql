CREATE DATABASE IF NOT EXISTS bd_milton_escamilla_esthercita 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE bd_milton_escamilla_esthercita;

-- 1. Dimension Tables
CREATE TABLE eco_cities (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    city_name VARCHAR(80) NOT NULL,
    UNIQUE KEY uq_city_name (city_name)
);

CREATE TABLE eco_clients (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    client_name VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_client_name (client_name)
);

CREATE TABLE eco_categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL,
    UNIQUE KEY uq_category_name (category_name)
);

CREATE TABLE eco_distribution_centers (
    center_id INT AUTO_INCREMENT PRIMARY KEY,
    center_name VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_center_name (center_name)
);

-- 2. Products Table
CREATE TABLE eco_products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category_id INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    UNIQUE KEY uq_product_name (product_name),
    CONSTRAINT chk_unit_price CHECK (unit_price >= 0),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES eco_categories(category_id)
);

-- 3. Fact Table
CREATE TABLE eco_orders (
    order_id VARCHAR(15) PRIMARY KEY, 
    client_id INT NOT NULL,
    center_id INT NOT NULL,
    city_id INT NOT NULL,
    order_date DATE NOT NULL,
    CONSTRAINT fk_orders_client FOREIGN KEY (client_id) REFERENCES eco_clients(client_id),
    CONSTRAINT fk_orders_center FOREIGN KEY (center_id) REFERENCES eco_distribution_centers(center_id),
    CONSTRAINT fk_orders_city FOREIGN KEY (city_id) REFERENCES eco_cities(city_id)
);

-- 4. Intersection/Detail Table
CREATE TABLE eco_order_details (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(15) NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    UNIQUE KEY uq_order_product (order_id, product_id),
    CONSTRAINT chk_quantity CHECK (quantity > 0),
    CONSTRAINT chk_detail_price CHECK (unit_price >= 0),
    CONSTRAINT fk_details_order FOREIGN KEY (order_id) REFERENCES eco_orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_details_product FOREIGN KEY (product_id) REFERENCES eco_products(product_id)
);

-- 5. Inventory Table
CREATE TABLE eco_inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    center_id INT NOT NULL,
    stock INT NOT NULL,
    UNIQUE KEY uq_product_center (product_id, center_id),
    CONSTRAINT chk_stock CHECK (stock >= 0),
    CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) REFERENCES eco_products(product_id),
    CONSTRAINT fk_inventory_center FOREIGN KEY (center_id) REFERENCES eco_distribution_centers(center_id)
);

-- 6. Essential Indexes for Query Performance
CREATE INDEX idx_orders_client ON eco_orders(client_id);
CREATE INDEX idx_orders_center ON eco_orders(center_id);
CREATE INDEX idx_orders_city ON eco_orders(city_id);
CREATE INDEX idx_inventory_center ON eco_inventory(center_id);


