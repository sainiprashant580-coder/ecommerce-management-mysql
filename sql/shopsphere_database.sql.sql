CREATE DATABASE shopsphere;

USE shopsphere;
-- CUSTOMERS :
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    registration_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    account_status ENUM('ACTIVE','INACTIVE','BLOCKED')
        DEFAULT 'ACTIVE'
);
 -- ADDRESSES:
CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_line VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(15),
    country VARCHAR(100) DEFAULT 'India',

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);
-- CATEGORIES:
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- PRODUCTS :
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    sku VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    price DECIMAL(12,2) NOT NULL,
    product_status ENUM('ACTIVE','INACTIVE','DISCONTINUED')
        DEFAULT 'ACTIVE',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_product_price CHECK (price > 0),

    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- SUPPLIERS:
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    city VARCHAR(100),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- SUPPLIER PRODUCTS:
CREATE TABLE supplier_products (
    supplier_id INT NOT NULL,
    product_id INT NOT NULL,
    purchase_price DECIMAL(12,2) NOT NULL,

    PRIMARY KEY (supplier_id, product_id),

    CONSTRAINT chk_purchase_price
        CHECK (purchase_price > 0),

    FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
); 

-- inventory:
CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,
    quantity INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 10,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CHECK (quantity >= 0),
    CHECK (reorder_level >= 0),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

-- ORDERS: 
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM(
        'PENDING',
        'CONFIRMED',
        'PROCESSING',
        'SHIPPED',
        'DELIVERED',
        'CANCELLED'
    ) DEFAULT 'PENDING',
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,

    CHECK (total_amount >= 0),

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- ORDERS ITEMS :
CREATE TABLE order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,

    CHECK (quantity > 0),
    CHECK (unit_price > 0),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

-- PAYMENTS :
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_method ENUM(
        'UPI',
        'CARD',
        'NET_BANKING',
        'COD'
    ) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    payment_status ENUM(
        'PENDING',
        'SUCCESS',
        'FAILED',
        'REFUNDED'
    ) DEFAULT 'PENDING',
    transaction_reference VARCHAR(100) UNIQUE,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    CHECK (amount > 0),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);

-- refunds :
CREATE TABLE refunds (
    refund_id INT AUTO_INCREMENT PRIMARY KEY,
    payment_id INT NOT NULL,
    refund_amount DECIMAL(12,2) NOT NULL,
    refund_reason VARCHAR(255),
    refund_status ENUM(
        'REQUESTED',
        'APPROVED',
        'PROCESSED',
        'REJECTED'
    ) DEFAULT 'REQUESTED',
    refund_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    CHECK (refund_amount > 0),

    FOREIGN KEY (payment_id)
        REFERENCES payments(payment_id)
);

-- SHIPMENTS :
CREATE TABLE shipments (
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    tracking_number VARCHAR(100) UNIQUE,
    courier_name VARCHAR(100),
    shipment_status ENUM(
        'PACKED',
        'SHIPPED',
        'IN_TRANSIT',
        'DELIVERED',
        'RETURNED'
    ) DEFAULT 'PACKED',
    shipped_date DATETIME,
    delivered_date DATETIME,

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);

-- EMPLOYEES :
CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    designation VARCHAR(100),
    joining_date DATE,
    employee_status ENUM('ACTIVE','INACTIVE')
        DEFAULT 'ACTIVE'
);

-- STOCK MOVEMENTS:
CREATE TABLE stock_movements (
    movement_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    movement_type ENUM(
        'IN',
        'OUT',
        'RETURN',
        'ADJUSTMENT'
    ) NOT NULL,
    quantity INT NOT NULL,
    reference_type VARCHAR(50),
    reference_id BIGINT,
    movement_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    remarks VARCHAR(255),

    CHECK (quantity > 0),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

-- audit logs :
CREATE TABLE audit_logs (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(100) NOT NULL,
    record_id BIGINT NOT NULL,
    action_type ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    old_values JSON,
    new_values JSON,
    action_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    performed_by VARCHAR(100)
);


SHOW TABLES;

DESCRIBE customers;

DESCRIBE products;

DESCRIBE orders;

SELECT
    TABLE_NAME,
    TABLE_ROWS
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'shopsphere';


USE shopsphere;

INSERT INTO categories
(category_id, category_name, description)
VALUES
(1, 'Electronics', 'Electronic devices'),
(2, 'Mobile Phones', 'Smartphones and accessories'),
(3, 'Computers', 'Laptops and computer accessories'),
(4, 'Home Appliances', 'Household electronic appliances'),
(5, 'Fashion', 'Clothing and fashion products');

INSERT INTO customers
(customer_id, first_name, last_name, email, phone, account_status)
VALUES
(1, 'Rahul', 'Sharma', 'rahul@gmail.com', '9876543210', 'ACTIVE'),
(2, 'Amit', 'Verma', 'amit@gmail.com', '9876543211', 'ACTIVE'),
(3, 'Priya', 'Singh', 'priya@gmail.com', '9876543212', 'ACTIVE'),
(4, 'Neha', 'Gupta', 'neha@gmail.com', '9876543213', 'ACTIVE'),
(5, 'Rohit', 'Kumar', 'rohit@gmail.com', '9876543214', 'INACTIVE'),
(6, 'Anjali', 'Mehta', 'anjali@gmail.com', '9876543215', 'ACTIVE'),
(7, 'Vikas', 'Yadav', 'vikas@gmail.com', '9876543216', 'ACTIVE'),
(8, 'Sneha', 'Patel', 'sneha@gmail.com', '9876543217', 'ACTIVE');

INSERT INTO addresses
(customer_id, address_line, city, state, postal_code)
VALUES
(1, 'Sector 14', 'Gurugram', 'Haryana', '122001'),
(1, 'Sector 21', 'Gurugram', 'Haryana', '122016'),
(2, 'Civil Lines', 'Rewari', 'Haryana', '123401'),
(3, 'Sector 62', 'Noida', 'Uttar Pradesh', '201309'),
(4, 'Model Town', 'Delhi', 'Delhi', '110009'),
(5, 'Sector 15', 'Faridabad', 'Haryana', '121007'),
(6, 'Sector 45', 'Gurugram', 'Haryana', '122003'),
(7, 'City Centre', 'Jaipur', 'Rajasthan', '302001'),
(8, 'Sector 10', 'Rohtak', 'Haryana', '124001');

INSERT INTO suppliers
(supplier_id, supplier_name, email, phone, city)
VALUES
(1, 'Tech Distributors India', 'tech@gmail.com', '9811111111', 'Delhi'),
(2, 'Digital Wholesale Ltd', 'digital@gmail.com', '9822222222', 'Mumbai'),
(3, 'Electro Hub', 'electro@gmail.com', '9833333333', 'Gurugram'),
(4, 'Fashion World', 'fashion@gmail.com', '9844444444', 'Jaipur');


INSERT INTO products
(product_id, category_id, product_name, sku, price)
VALUES
(101, 1, 'Samsung Smart TV', 'TV001', 45000),
(102, 2, 'iPhone 15', 'MOB001', 65000),
(103, 2, 'Samsung Galaxy S24', 'MOB002', 55000),
(104, 3, 'HP Pavilion Laptop', 'LAP001', 72000),
(105, 3, 'Dell Inspiron Laptop', 'LAP002', 68000),
(106, 4, 'LG Washing Machine', 'WM001', 32000),
(107, 4, 'Samsung Refrigerator', 'RF001', 38000),
(108, 1, 'Sony Headphones', 'AUD001', 5000),
(109, 5, 'Men Casual Shirt', 'FAS001', 1500),
(110, 1, 'Bluetooth Speaker', 'AUD002', 3500);

INSERT INTO supplier_products
(supplier_id, product_id, purchase_price)
VALUES
(1, 101, 38000),
(1, 102, 55000),
(1, 104, 62000),
(2, 103, 47000),
(2, 105, 59000),
(2, 108, 3500),
(3, 106, 27000),
(3, 107, 32000),
(3, 110, 2500),
(4, 109, 900);


INSERT INTO inventory
(product_id, quantity, reorder_level)
VALUES
(101, 25, 5),
(102, 15, 5),
(103, 30, 10),
(104, 12, 5),
(105, 18, 5),
(106, 8, 5),
(107, 20, 5),
(108, 50, 10),
(109, 100, 20),
(110, 6, 10);

INSERT INTO orders
(order_id, customer_id, order_status, total_amount)
VALUES
(1001, 1, 'DELIVERED', 45000),
(1002, 2, 'DELIVERED', 65000),
(1003, 3, 'SHIPPED', 55000),
(1004, 4, 'PROCESSING', 72000),
(1005, 1, 'DELIVERED', 10000),
(1006, 5, 'CANCELLED', 68000),
(1007, 6, 'PENDING', 38000),
(1008, 7, 'DELIVERED', 3500),
(1009, 8, 'SHIPPED', 3000),
(1010, 2, 'DELIVERED', 77000);


INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(1001, 101, 1, 45000),
(1002, 102, 1, 65000),
(1003, 103, 1, 55000),
(1004, 104, 1, 72000),
(1005, 108, 2, 5000),
(1006, 105, 1, 68000),
(1007, 107, 1, 38000),
(1008, 110, 1, 3500),
(1009, 109, 2, 1500),
(1010, 106, 1, 32000),
(1010, 108, 1, 5000),
(1010, 110, 10, 4000);


INSERT INTO payments
(payment_id, order_id, payment_method, amount,
 payment_status, transaction_reference)
VALUES
(5001, 1001, 'UPI', 45000, 'SUCCESS', 'TXN001'),
(5002, 1002, 'CARD', 65000, 'SUCCESS', 'TXN002'),
(5003, 1003, 'UPI', 55000, 'SUCCESS', 'TXN003'),
(5004, 1004, 'CARD', 72000, 'PENDING', 'TXN004'),
(5005, 1005, 'UPI', 10000, 'SUCCESS', 'TXN005'),
(5006, 1006, 'CARD', 68000, 'FAILED', 'TXN006'),
(5007, 1007, 'COD', 38000, 'PENDING', 'TXN007'),
(5008, 1008, 'UPI', 3500, 'SUCCESS', 'TXN008'),
(5009, 1009, 'UPI', 3000, 'SUCCESS', 'TXN009'),
(5010, 1010, 'CARD', 77000, 'SUCCESS', 'TXN010');


INSERT INTO refunds
(payment_id, refund_amount, refund_reason, refund_status)
VALUES
(5005, 2000, 'Partial refund for damaged item', 'PROCESSED');

INSERT INTO shipments
(order_id, tracking_number, courier_name, shipment_status)
VALUES
(1001, 'SHIP001', 'Blue Dart', 'DELIVERED'),
(1002, 'SHIP002', 'Delhivery', 'DELIVERED'),
(1003, 'SHIP003', 'Blue Dart', 'SHIPPED'),
(1004, 'SHIP004', 'DTDC', 'PACKED'),
(1005, 'SHIP005', 'Delhivery', 'DELIVERED'),
(1008, 'SHIP008', 'DTDC', 'DELIVERED'),
(1009, 'SHIP009', 'Blue Dart', 'SHIPPED'),
(1010, 'SHIP010', 'Delhivery', 'DELIVERED');


INSERT INTO employees
(employee_name, email, designation, joining_date)
VALUES
('Raj Malhotra', 'raj@shopsphere.com', 'Manager', '2023-01-10'),
('Pooja Singh', 'pooja@shopsphere.com', 'Sales Executive', '2024-03-15'),
('Karan Mehta', 'karan@shopsphere.com', 'Inventory Manager', '2023-06-20');

INSERT INTO stock_movements
(product_id, movement_type, quantity, reference_type, reference_id, remarks)
VALUES
(101, 'IN', 30, 'PURCHASE', 1, 'Initial stock'),
(101, 'OUT', 5, 'ORDER', 1001, 'Order fulfillment'),
(102, 'IN', 20, 'PURCHASE', 2, 'Initial stock'),
(102, 'OUT', 5, 'ORDER', 1002, 'Order fulfillment'),
(108, 'IN', 60, 'PURCHASE', 3, 'Initial stock'),
(108, 'OUT', 10, 'ORDER', 1005, 'Order fulfillment');


SELECT COUNT(*) AS total_customers
FROM customers;

SELECT COUNT(*) AS total_products
FROM products;

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price AS line_total
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
ORDER BY o.order_id;


SELECT
    p.product_name,
    i.quantity,
    i.reorder_level,
    CASE
        WHEN i.quantity <= i.reorder_level
        THEN 'LOW STOCK'
        ELSE 'AVAILABLE'
    END AS stock_status
FROM products p
JOIN inventory i
    ON p.product_id = i.product_id;
    
    -- =================== CRUD OPERATIONS=====================================
    -- Create a new customer
    INSERT INTO customers
(first_name, last_name, email, phone)
VALUES
('Arjun', 'Sharma', 'arjun@gmail.com', '9876500011');

-- SHOW ALL CUSTOMERS FROM CUSTOMER
SELECT * FROM customers;

--  SEARCH DATA ON THE BASIS OF GIVEN EMAIL:
SELECT * FROM customers WHERE email = 'arjun@gmail.com';

-- SELECT FOLLOWING DATA ON A GIVEN CONDITION
SELECT customer_id, first_name, last_name, email, phone FROM customers WHERE first_name LIKE 'A%'; 

-- UPDATE FOLLOWING DEATILS OF CUSTOMER
UPDATE customers SET phone = '9999999999', account_status = 'ACTIVE' WHERE customer_id = 9;

-- DELETE AN CUSTOMER FROM RECORD
UPDATE customers SET account_status = 'INACTIVE' WHERE customer_id = 9;

-- INSERTING DATA IN PRODUCTS TABLE
INSERT INTO products (category_id, product_name, sku, description, price)
 VALUES (2, 'OnePlus 13', 'MOB003','OnePlus flagship smartphone', 62000);

-- SELECT PRODUCT WITH THEIR CATEGORIES
SELECT p.product_id, p.product_name, p.sku, c.category_name, p.price, p.product_status
 FROM products p JOIN categories c ON p.category_id = c.category_id;

-- SELECT PRODUCTS DATA WITH CATEGORY WITH A CONDITION
SELECT p.product_name, p.price, c.category_name 
FROM products p JOIN categories c ON p.category_id = c.category_id 
WHERE c.category_name = 'Mobile Phones';
    
-- SELECT PRODUCTS FROM A GIVEN PRICE RANGE
SELECT * FROM products
WHERE price BETWEEN 10000 AND 70000
ORDER BY price DESC;

-- Update product price
UPDATE products SET price = 60000
WHERE sku = 'MOB003';

-- Update product status
UPDATE products SET product_status = 'INACTIVE'
WHERE sku = 'MOB003';

-- Delete a product
-- First, check whether the product is referenced by other tables.
SELECT *
FROM products
WHERE product_id = 111;

SELECT *
FROM order_items
WHERE product_id = 111;

SELECT *
FROM inventory
WHERE product_id = 111;

-- If the product has historical transactions, retain it and mark it discontinued instead:
UPDATE products SET product_status = 'DISCONTINUED'
WHERE product_id = 111;

-- Add inventory for a new product
INSERT INTO inventory (product_id, quantity, reorder_level)
VALUES (111, 100, 20);

-- Display inventory report
SELECT p.product_id, p.product_name, i.quantity, i.reorder_level,
    CASE
        WHEN i.quantity = 0 THEN 'OUT OF STOCK'
        WHEN i.quantity <= i.reorder_level THEN 'LOW STOCK'
        ELSE 'IN STOCK'
    END AS stock_status
FROM products p
JOIN inventory i
    ON p.product_id = i.product_id
ORDER BY i.quantity ASC;

-- Update inventory
-- Suppose 20 new units arrive from a supplier.
UPDATE inventory SET quantity = quantity + 20
WHERE product_id = 111;

-- Find low-stock products
SELECT p.product_name, i.quantity, i.reorder_level
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
WHERE i.quantity <= i.reorder_level;

-- Find products that are out of stock
SELECT p.product_name, i.quantity
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
WHERE i.quantity = 0;


-- Create a new customer order
START TRANSACTION;

-- Create order
INSERT INTO orders
(customer_id, order_status, total_amount)
VALUES
(1, 'PENDING', 0);

-- Save newly generated order ID
SET @new_order_id = LAST_INSERT_ID();

-- Add products to order
INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(@new_order_id, 108, 2, 5000),
(@new_order_id, 110, 1, 3500);

-- Calculate order total
UPDATE orders
SET total_amount = (
    SELECT SUM(quantity * unit_price)
    FROM order_items
    WHERE order_id = @new_order_id
)
WHERE order_id = @new_order_id;

COMMIT;

-- Display all orders with customer names
SELECT o.order_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_date,
    o.order_status,
    o.total_amount
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;

-- Find orders belonging to a particular customer
SELECT
    o.order_id,
    o.order_status,
    o.total_amount,
    o.order_date
FROM orders o
WHERE o.customer_id = 1;

-- Find order details
SELECT
    o.order_id,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price AS subtotal
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_id = 1001;

-- Update order status
UPDATE orders
SET order_status = 'PROCESSING'
WHERE order_id = 1001;


-- Cancel an order
UPDATE orders
SET order_status = 'CANCELLED'
WHERE order_id = 1001
AND order_status IN ('PENDING', 'CONFIRMED');

-- Display first five customers
SELECT *
FROM customers
ORDER BY customer_id
LIMIT 5;

-- Display next five customers
SELECT *
FROM customers
ORDER BY customer_id
LIMIT 5 OFFSET 5;


-- Search orders by date
SELECT *
FROM orders
WHERE order_date >= '2026-01-01'
AND order_date < '2027-01-01';


-- Search orders by status
SELECT *
FROM orders
WHERE order_status = 'DELIVERED';


-- Search products dynamically
SELECT *
FROM products
WHERE product_name LIKE '%Samsung%'
OR sku LIKE '%Samsung%';


SELECT COUNT(*) AS total_customers
FROM customers;

SELECT COUNT(*) AS total_products
FROM products;

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT COUNT(*) AS total_order_items
FROM order_items;

SELECT *
FROM inventory
ORDER BY quantity;

-- ----------------- Advanced SQL & Business Analytics -----------------------------
-- ---------------------------------------------------------------------------------

-- Find the total revenue generated by each order.
SELECT
    o.order_id,
    c.first_name,
    c.last_name,
    SUM(oi.quantity * oi.unit_price) AS order_revenue
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    c.first_name,
    c.last_name
ORDER BY order_revenue DESC;


-- Identify which products sell the most units.
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_units_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'CANCELLED'
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_units_sold DESC
LIMIT 5;


-- Find High-Value Customers
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(o.total_amount) AS total_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status <> 'CANCELLED'
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING SUM(o.total_amount) > 50000
ORDER BY total_order_value DESC;


-- Products That Have Never Been Ordered
SELECT
    p.product_id,
    p.product_name,
    p.price
FROM products p
left join order_items oi
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- Find Customers Who Have Never Ordered
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- ------------------------------------------------------------------------
-- Subqueries: Products Above Average Price --------------------------------
SELECT
    product_name,
    price
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
)
ORDER BY price DESC;

-- Subqueries: Products Above Average Price =================
-- Find customers whose total spending exceeds ₹50,000 on non-cancelled orders.
WITH customer_spending AS
(
    SELECT
        customer_id,
        SUM(total_amount) AS total_spending
    FROM orders
    WHERE order_status <> 'CANCELLED'
    GROUP BY customer_id
)

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    cs.total_spending
FROM customers c
JOIN customer_spending cs
    ON c.customer_id = cs.customer_id
WHERE cs.total_spending > 50000;


-- Rank products based on their total sales revenue.
WITH product_sales AS
(
    SELECT
        p.product_id,
        p.product_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi
        ON p.product_id = oi.product_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status <> 'CANCELLED'
    GROUP BY
        p.product_id,
        p.product_name
)

SELECT
    product_name,
    revenue,
    RANK() OVER (
        ORDER BY revenue DESC
    ) AS sales_rank
FROM product_sales;


-- best-selling product in every category.
WITH category_sales AS
(
    SELECT
        c.category_name,
        p.product_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM categories c
    JOIN products p
        ON c.category_id = p.category_id
    JOIN order_items oi
        ON p.product_id = oi.product_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status <> 'CANCELLED'
    GROUP BY
        c.category_name,
        p.product_id,
        p.product_name
)

SELECT
    category_name,
    product_name,
    revenue,
    ROW_NUMBER() OVER (
        PARTITION BY category_name
        ORDER BY revenue DESC
    ) AS category_rank
FROM category_sales;


-- how much each customer has spent throughout their relationship with ShopSphere.
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value,
    AVG(o.total_amount) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status IN ('DELIVERED', 'SHIPPED')
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY lifetime_value DESC;


-- Find products that need restocking.
SELECT
    p.product_name,
    i.quantity,
    i.reorder_level,
    CASE
        WHEN i.quantity = 0 THEN 'OUT OF STOCK'
        WHEN i.quantity <= i.reorder_level THEN 'REORDER NOW'
        WHEN i.quantity <= i.reorder_level * 2 THEN 'MONITOR'
        ELSE 'HEALTHY'
    END AS inventory_status
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
ORDER BY i.quantity ASC;

-- total successful, pending and failed payments.
SELECT
    payment_status,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount
FROM payments
GROUP BY payment_status;


-- Calculate sales month by month
SELECT
    YEAR(order_date) AS sales_year,
    MONTH(order_date) AS sales_month,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS sales_amount
FROM orders
WHERE order_status = 'DELIVERED'
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY sales_year, sales_month;


-- ===========================================================
-- ============ Advanced: Revenue vs Payment Reconciliation ==
-- whether the successful payments match the amounts recorded against each order.
SELECT
    o.order_id,
    o.total_amount AS order_amount,
    COALESCE(
        SUM(
            CASE
                WHEN p.payment_status = 'SUCCESS'
                THEN p.amount
                ELSE 0
            END
        ), 0
    ) AS successful_payments,
    o.total_amount - COALESCE(
        SUM(
            CASE
                WHEN p.payment_status = 'SUCCESS'
                THEN p.amount
                ELSE 0
            END
        ), 0
    ) AS balance_difference
FROM orders o
LEFT JOIN payments p
    ON o.order_id = p.order_id
GROUP BY o.order_id, o.total_amount
ORDER BY o.order_id;

-- ======================== Database Automation==================================

USE shopsphere;

DELIMITER $$

CREATE PROCEDURE sp_create_order(
    IN p_customer_id INT,
    IN p_items JSON
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_product_id INT;
    DECLARE v_qty INT;
    DECLARE v_available INT;
    DECLARE v_price DECIMAL(12,2);
    DECLARE v_total DECIMAL(14,2) DEFAULT 0;
    DECLARE v_order_id INT;
    DECLARE v_check INT DEFAULT 0;

    -- Cursor for checking stock in product ID order.
    DECLARE cur_validate CURSOR FOR
        SELECT jt.product_id, SUM(jt.quantity)
        FROM JSON_TABLE(
            p_items,
            '$[*]' COLUMNS (
                product_id INT PATH '$.product_id',
                quantity INT PATH '$.quantity'
            )
        ) AS jt
        GROUP BY jt.product_id
        ORDER BY jt.product_id;

    -- Cursor for inserting order items and updating stock.
    DECLARE cur_insert CURSOR FOR
        SELECT jt.product_id, SUM(jt.quantity)
        FROM JSON_TABLE(
            p_items,
            '$[*]' COLUMNS (
                product_id INT PATH '$.product_id',
                quantity INT PATH '$.quantity'
            )
        ) AS jt
        GROUP BY jt.product_id
        ORDER BY jt.product_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    -- Any SQL error rolls back the entire order.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 1. Validate customer ID.
    IF p_customer_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer ID is required';
    END IF;

    SELECT COUNT(*)
    INTO v_check
    FROM customers
    WHERE customer_id = p_customer_id
      AND account_status = 'ACTIVE';

    IF v_check = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer does not exist or is not active';
    END IF;

    -- 2. Validate JSON input.
    IF p_items IS NULL
       OR JSON_TYPE(p_items) <> 'ARRAY'
       OR JSON_LENGTH(p_items) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Provide a non-empty JSON array of order items';
    END IF;

    SELECT COUNT(*)
    INTO v_check
    FROM JSON_TABLE(
        p_items,
        '$[*]' COLUMNS (
            product_id INT PATH '$.product_id',
            quantity INT PATH '$.quantity'
        )
    ) AS jt
    WHERE jt.product_id IS NULL
       OR jt.product_id <= 0
       OR jt.quantity IS NULL
       OR jt.quantity <= 0;

    IF v_check > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Every item needs a valid product_id and positive quantity';
    END IF;

    -- 3. Lock inventory rows and validate products and stock.
    SET v_done = 0;
    OPEN cur_validate;

    validate_loop: LOOP
        FETCH cur_validate INTO v_product_id, v_qty;

        IF v_done = 1 THEN
            LEAVE validate_loop;
        END IF;

        SELECT COUNT(*)
        INTO v_check
        FROM products
        WHERE product_id = v_product_id
          AND product_status = 'ACTIVE';

        IF v_check = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A product does not exist or is inactive';
        END IF;

        SELECT COUNT(*)
        INTO v_check
        FROM inventory
        WHERE product_id = v_product_id;

        IF v_check = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Inventory record is missing for a product';
        END IF;

        -- Lock this inventory row until COMMIT or ROLLBACK.
        SELECT quantity
        INTO v_available
        FROM inventory
        WHERE product_id = v_product_id
        FOR UPDATE;

        IF v_available < v_qty THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient stock for a product';
        END IF;

        SELECT price
        INTO v_price
        FROM products
        WHERE product_id = v_product_id;

        SET v_total = v_total + (v_price * v_qty);
    END LOOP;

    CLOSE cur_validate;

    -- 4. Create the order.
    INSERT INTO orders (
        customer_id,
        order_status,
        total_amount
    )
    VALUES (
        p_customer_id,
        'CONFIRMED',
        v_total
    );

    SET v_order_id = LAST_INSERT_ID();

    -- 5. Insert items, reduce stock, and record stock movements.
    SET v_done = 0;
    OPEN cur_insert;

    insert_loop: LOOP
        FETCH cur_insert INTO v_product_id, v_qty;

        IF v_done = 1 THEN
            LEAVE insert_loop;
        END IF;

        SELECT price
        INTO v_price
        FROM products
        WHERE product_id = v_product_id;

        INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price
        )
        VALUES (
            v_order_id,
            v_product_id,
            v_qty,
            v_price
        );

        UPDATE inventory
        SET quantity = quantity - v_qty
        WHERE product_id = v_product_id
          AND quantity >= v_qty;

        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock update failed; order cancelled';
        END IF;

        INSERT INTO stock_movements (
            product_id,
            movement_type,
            quantity,
            reference_type,
            reference_id,
            remarks
        )
        VALUES (
            v_product_id,
            'OUT',
            v_qty,
            'ORDER',
            v_order_id,
            'Stock reduced after order creation'
        );

    END LOOP;

    CLOSE cur_insert;

    -- 6. Commit everything together.
    COMMIT;

    -- 7. Return the created order details.
    SELECT
        order_id,
        customer_id,
        order_status,
        total_amount,
        order_date
    FROM orders
    WHERE order_id = v_order_id;

END $$

DELIMITER ;


--  to check if the procedure  is working
CALL sp_create_order(
    1,
    '[
        {"product_id": 108, "quantity": 2},
        {"product_id": 110, "quantity": 1}
    ]'
);

-- Check the new order
SELECT *
FROM orders
ORDER BY order_id DESC
LIMIT 1;

-- Check its order items
SELECT
    oi.order_id,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price AS subtotal
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
ORDER BY oi.order_id DESC;

-- Check updated inventory
SELECT
    p.product_name,
    i.quantity AS available_stock
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
WHERE p.product_id IN (108, 110);

-- Check stock movement history
SELECT *
FROM stock_movements
WHERE reference_type = 'ORDER'
ORDER BY movement_id DESC;


-- == error handling==
-- ===================
CALL sp_create_order(
    1,
    '[{"product_id": 110, "quantity": 999}]'
);



USE shopsphere;

-- GST rate applicable to the product
ALTER TABLE products
ADD COLUMN gst_rate DECIMAL(5,2) NOT NULL DEFAULT 0.00;

-- Financial details saved for each purchased item
ALTER TABLE order_items
ADD COLUMN discount_rate DECIMAL(5,2) NOT NULL DEFAULT 0.00,
ADD COLUMN discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
ADD COLUMN taxable_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
ADD COLUMN gst_rate DECIMAL(5,2) NOT NULL DEFAULT 0.00,
ADD COLUMN tax_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
ADD COLUMN line_total DECIMAL(12,2) NOT NULL DEFAULT 0.00;


-- This function calculates the discount amount from a price and discount percentage.

DELIMITER $$

CREATE FUNCTION fn_calculate_discount(
    p_amount DECIMAL(12,2),
    p_discount_rate DECIMAL(5,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
NO SQL
BEGIN
    RETURN ROUND(
        p_amount * p_discount_rate / 100,
        2
    );
END $$

DELIMITER ;

-- GST is calculated on the taxable amount after discount.

DELIMITER $$

CREATE FUNCTION fn_calculate_gst(
    p_taxable_amount DECIMAL(12,2),
    p_gst_rate DECIMAL(5,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
NO SQL
BEGIN
    RETURN ROUND(
        p_taxable_amount * p_gst_rate / 100,
        2
    );
END $$

DELIMITER ;


SELECT
    fn_calculate_discount(10000, 10) AS discount,
    fn_calculate_gst(9000, 18) AS gst;
    
    DESCRIBE products;
DESCRIBE order_items;

SHOW FUNCTION STATUS
WHERE Db = 'shopsphere';

-- It replaces the earlier sp_create_order.

USE shopsphere;

DROP PROCEDURE IF EXISTS sp_create_order;

DELIMITER $$

CREATE PROCEDURE sp_create_order(
    IN p_customer_id INT,
    IN p_items JSON
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_product_id INT;
    DECLARE v_qty INT;
    DECLARE v_discount_rate DECIMAL(5,2);
    DECLARE v_available INT;

    DECLARE v_price DECIMAL(12,2);
    DECLARE v_gst_rate DECIMAL(5,2);
    DECLARE v_discount_amount DECIMAL(12,2);
    DECLARE v_taxable_amount DECIMAL(12,2);
    DECLARE v_tax_amount DECIMAL(12,2);
    DECLARE v_line_total DECIMAL(12,2);

    DECLARE v_total DECIMAL(14,2) DEFAULT 0;
    DECLARE v_order_id INT;
    DECLARE v_check INT DEFAULT 0;

    DECLARE cur_validate CURSOR FOR
        SELECT
            jt.product_id,
            jt.quantity,
            COALESCE(jt.discount_rate, 0)
        FROM JSON_TABLE(
            p_items,
            '$[*]' COLUMNS (
                product_id INT PATH '$.product_id',
                quantity INT PATH '$.quantity',
                discount_rate DECIMAL(5,2)
                    PATH '$.discount_rate'
                    NULL ON EMPTY
                    NULL ON ERROR
            )
        ) AS jt
        ORDER BY jt.product_id;

    DECLARE cur_insert CURSOR FOR
        SELECT
            jt.product_id,
            jt.quantity,
            COALESCE(jt.discount_rate, 0)
        FROM JSON_TABLE(
            p_items,
            '$[*]' COLUMNS (
                product_id INT PATH '$.product_id',
                quantity INT PATH '$.quantity',
                discount_rate DECIMAL(5,2)
                    PATH '$.discount_rate'
                    NULL ON EMPTY
                    NULL ON ERROR
            )
        ) AS jt
        ORDER BY jt.product_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 1. Validate customer.
    IF p_customer_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer ID is required';
    END IF;

    SELECT COUNT(*)
    INTO v_check
    FROM customers
    WHERE customer_id = p_customer_id
      AND account_status = 'ACTIVE';

    IF v_check = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer does not exist or is inactive';
    END IF;

    -- 2. Validate JSON array.
    IF p_items IS NULL
       OR JSON_TYPE(p_items) <> 'ARRAY'
       OR JSON_LENGTH(p_items) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Provide a non-empty JSON array';
    END IF;

    -- Validate product IDs, quantities and discounts.
    SELECT COUNT(*)
    INTO v_check
    FROM JSON_TABLE(
        p_items,
        '$[*]' COLUMNS (
            product_id INT PATH '$.product_id',
            quantity INT PATH '$.quantity',
            discount_rate DECIMAL(5,2)
                PATH '$.discount_rate'
                NULL ON EMPTY
                NULL ON ERROR
        )
    ) AS jt
    WHERE jt.product_id IS NULL
       OR jt.product_id <= 0
       OR jt.quantity IS NULL
       OR jt.quantity <= 0
       OR COALESCE(jt.discount_rate, 0) < 0
       OR COALESCE(jt.discount_rate, 0) > 100;

    IF v_check > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid product, quantity or discount rate';
    END IF;

    -- 3. Validate products and lock inventory.
    SET v_done = 0;
    OPEN cur_validate;

    validate_loop: LOOP
        FETCH cur_validate
        INTO v_product_id, v_qty, v_discount_rate;

        IF v_done = 1 THEN
            LEAVE validate_loop;
        END IF;

        SELECT COUNT(*)
        INTO v_check
        FROM products
        WHERE product_id = v_product_id
          AND product_status = 'ACTIVE';

        IF v_check = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Product does not exist or is inactive';
        END IF;

        SELECT price, gst_rate
        INTO v_price, v_gst_rate
        FROM products
        WHERE product_id = v_product_id;

        IF v_gst_rate < 0 OR v_gst_rate > 100 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid GST rate configured for product';
        END IF;

        SELECT COUNT(*)
        INTO v_check
        FROM inventory
        WHERE product_id = v_product_id;

        IF v_check = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Inventory record is missing';
        END IF;

        SELECT quantity
        INTO v_available
        FROM inventory
        WHERE product_id = v_product_id
        FOR UPDATE;

        IF v_available < v_qty THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient stock for product';
        END IF;

        -- Calculate discount, GST and final line amount.
        SET v_discount_amount =
            fn_calculate_discount(
                v_price * v_qty,
                v_discount_rate
            );

        SET v_taxable_amount =
            (v_price * v_qty) - v_discount_amount;

        SET v_tax_amount =
            fn_calculate_gst(
                v_taxable_amount,
                v_gst_rate
            );

        SET v_line_total =
            v_taxable_amount + v_tax_amount;

        SET v_total = v_total + v_line_total;

    END LOOP;

    CLOSE cur_validate;

    -- 4. Create order with final calculated total.
    INSERT INTO orders (
        customer_id,
        order_status,
        total_amount
    )
    VALUES (
        p_customer_id,
        'CONFIRMED',
        v_total
    );

    SET v_order_id = LAST_INSERT_ID();

    -- 5. Insert order items and update inventory.
    SET v_done = 0;
    OPEN cur_insert;

    insert_loop: LOOP
        FETCH cur_insert
        INTO v_product_id, v_qty, v_discount_rate;

        IF v_done = 1 THEN
            LEAVE insert_loop;
        END IF;

        SELECT price, gst_rate
        INTO v_price, v_gst_rate
        FROM products
        WHERE product_id = v_product_id;

        SET v_discount_amount =
            fn_calculate_discount(
                v_price * v_qty,
                v_discount_rate
            );

        SET v_taxable_amount =
            (v_price * v_qty) - v_discount_amount;

        SET v_tax_amount =
            fn_calculate_gst(
                v_taxable_amount,
                v_gst_rate
            );

        SET v_line_total =
            v_taxable_amount + v_tax_amount;

        INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price,
            discount_rate,
            discount_amount,
            taxable_amount,
            gst_rate,
            tax_amount,
            line_total
        )
        VALUES (
            v_order_id,
            v_product_id,
            v_qty,
            v_price,
            v_discount_rate,
            v_discount_amount,
            v_taxable_amount,
            v_gst_rate,
            v_tax_amount,
            v_line_total
        );

        UPDATE inventory
        SET quantity = quantity - v_qty
        WHERE product_id = v_product_id
          AND quantity >= v_qty;

        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock update failed';
        END IF;

        INSERT INTO stock_movements (
            product_id,
            movement_type,
            quantity,
            reference_type,
            reference_id,
            remarks
        )
        VALUES (
            v_product_id,
            'OUT',
            v_qty,
            'ORDER',
            v_order_id,
            'Stock reduced after order creation'
        );

    END LOOP;

    CLOSE cur_insert;

    COMMIT;

    -- 6. Return created order.
    SELECT
        order_id,
        customer_id,
        order_status,
        total_amount,
        order_date
    FROM orders
    WHERE order_id = v_order_id;

END $$

DELIMITER ;

-- Test the updated procedure
CALL sp_create_order(
    1,
    '[
        {"product_id": 108, "quantity": 1, "discount_rate": 10},
        {"product_id": 110, "quantity": 1}
    ]'
);

-- ===================================================================================================================
-- : MySQL Triggers and Audit Logging


-- Create product validation triggers
-- These triggers prevent invalid product prices and GST rates.

USE shopsphere;

DELIMITER $$

DROP TRIGGER IF EXISTS trg_products_before_insert$$

CREATE TRIGGER trg_products_before_insert
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product price must be greater than zero';
    END IF;

    IF NEW.gst_rate < 0 OR NEW.gst_rate > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'GST rate must be between 0 and 100';
    END IF;
END$$


DROP TRIGGER IF EXISTS trg_products_before_update$$

CREATE TRIGGER trg_products_before_update
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product price must be greater than zero';
    END IF;

    IF NEW.gst_rate < 0 OR NEW.gst_rate > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'GST rate must be between 0 and 100';
    END IF;
END$$

DELIMITER ;

-- Automatically record product changes
-- These three triggers write a record to audit_logs whenever a product is inserted, updated or deleted.

DELIMITER $$

DROP TRIGGER IF EXISTS trg_products_after_insert$$

CREATE TRIGGER trg_products_after_insert
AFTER INSERT ON products
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs (
        table_name,
        record_id,
        action_type,
        old_values,
        new_values
    )
    VALUES (
        'products',
        NEW.product_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'product_name', NEW.product_name,
            'sku', NEW.sku,
            'price', NEW.price,
            'gst_rate', NEW.gst_rate,
            'product_status', NEW.product_status
        )
    );
END$$


DROP TRIGGER IF EXISTS trg_products_after_update$$

CREATE TRIGGER trg_products_after_update
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs (
        table_name,
        record_id,
        action_type,
        old_values,
        new_values
    )
    VALUES (
        'products',
        NEW.product_id,
        'UPDATE',
        JSON_OBJECT(
            'product_name', OLD.product_name,
            'price', OLD.price,
            'gst_rate', OLD.gst_rate,
            'product_status', OLD.product_status
        ),
        JSON_OBJECT(
            'product_name', NEW.product_name,
            'price', NEW.price,
            'gst_rate', NEW.gst_rate,
            'product_status', NEW.product_status
        )
    );
END$$


DROP TRIGGER IF EXISTS trg_products_after_delete$$

CREATE TRIGGER trg_products_after_delete
AFTER DELETE ON products
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs (
        table_name,
        record_id,
        action_type,
        old_values,
        new_values
    )
    VALUES (
        'products',
        OLD.product_id,
        'DELETE',
        JSON_OBJECT(
            'product_name', OLD.product_name,
            'sku', OLD.sku,
            'price', OLD.price,
            'gst_rate', OLD.gst_rate,
            'product_status', OLD.product_status
        ),
        NULL
    );
END$$

DELIMITER ;


-- Protect inventory and record stock change
-- The next triggers protect inventory from negative quantities and automatically record changes in audit_logs.

DELIMITER $$

DROP TRIGGER IF EXISTS trg_inventory_before_insert$$

CREATE TRIGGER trg_inventory_before_insert
BEFORE INSERT ON inventory
FOR EACH ROW
BEGIN
    IF NEW.quantity < 0 OR NEW.reorder_level < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock and reorder level cannot be negative';
    END IF;
END$$


DROP TRIGGER IF EXISTS trg_inventory_before_update$$

CREATE TRIGGER trg_inventory_before_update
BEFORE UPDATE ON inventory
FOR EACH ROW
BEGIN
    IF NEW.quantity < 0 OR NEW.reorder_level < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock and reorder level cannot be negative';
    END IF;
END$$


DROP TRIGGER IF EXISTS trg_inventory_after_insert$$

CREATE TRIGGER trg_inventory_after_insert
AFTER INSERT ON inventory
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs (
        table_name,
        record_id,
        action_type,
        old_values,
        new_values
    )
    VALUES (
        'inventory',
        NEW.inventory_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'product_id', NEW.product_id,
            'quantity', NEW.quantity,
            'reorder_level', NEW.reorder_level
        )
    );
END$$


DROP TRIGGER IF EXISTS trg_inventory_after_update$$

CREATE TRIGGER trg_inventory_after_update
AFTER UPDATE ON inventory
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs (
        table_name,
        record_id,
        action_type,
        old_values,
        new_values
    )
    VALUES (
        'inventory',
        NEW.inventory_id,
        'UPDATE',
        JSON_OBJECT(
            'product_id', OLD.product_id,
            'quantity', OLD.quantity,
            'reorder_level', OLD.reorder_level
        ),
        JSON_OBJECT(
            'product_id', NEW.product_id,
            'quantity', NEW.quantity,
            'reorder_level', NEW.reorder_level
        )
    );
END$$

DELIMITER ;


UPDATE products
SET price = 46000
WHERE product_id = 101;

SELECT
    table_name,
    record_id,
    action_type,
    old_values,
    new_values,
    action_date,
    performed_by
FROM audit_logs
WHERE table_name = 'inventory'
ORDER BY action_date DESC
LIMIT 5;

DESCRIBE audit_logs;

UPDATE inventory
SET quantity = quantity + 5
WHERE product_id = 101;

UPDATE inventory
SET quantity = -10
WHERE product_id = 101;


SHOW TRIGGERS FROM shopsphere;

-- ==============================================================================================================
-- Automatic Low-Stock Monitoring

USE shopsphere;

CREATE TABLE IF NOT EXISTS low_stock_alerts (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    current_quantity INT NOT NULL,
    reorder_level INT NOT NULL,
    alert_status ENUM('OPEN', 'RESOLVED')
        NOT NULL DEFAULT 'OPEN',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    resolved_at DATETIME NULL,

    CONSTRAINT fk_alert_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
) ENGINE=InnoDB;

--================================================================
DELIMITER $$

CREATE PROCEDURE sp_check_low_stock()
BEGIN

    -- Update existing open alerts with current stock.
    UPDATE low_stock_alerts a
    JOIN inventory i
        ON a.product_id = i.product_id
    SET
        a.current_quantity = i.quantity,
        a.reorder_level = i.reorder_level
    WHERE a.alert_status = 'OPEN'
      AND i.quantity <= i.reorder_level;

    -- Resolve alerts when stock is above reorder level.
    UPDATE low_stock_alerts a
    JOIN inventory i
        ON a.product_id = i.product_id
    SET
        a.alert_status = 'RESOLVED',
        a.current_quantity = i.quantity,
        a.reorder_level = i.reorder_level,
        a.resolved_at = CURRENT_TIMESTAMP
    WHERE a.alert_status = 'OPEN'
      AND i.quantity > i.reorder_level;

    -- Create alerts for products that need restocking.
    INSERT INTO low_stock_alerts (
        product_id,
        current_quantity,
        reorder_level,
        alert_status
    )
    SELECT
        i.product_id,
        i.quantity,
        i.reorder_level,
        'OPEN'
    FROM inventory i
    WHERE i.quantity <= i.reorder_level
      AND NOT EXISTS (
          SELECT 1
          FROM low_stock_alerts a
          WHERE a.product_id = i.product_id
            AND a.alert_status = 'OPEN'
      );

END $$

DELIMITER ;
-- ----------------------------------
CALL sp_check_low_stock();
-- -----------------------------------
SELECT
    a.alert_id,
    p.product_name,
    a.current_quantity,
    a.reorder_level,
    a.alert_status,
    a.created_at
FROM low_stock_alerts a
JOIN products p
    ON a.product_id = p.product_id
ORDER BY a.created_at DESC;

-- Enable the MySQL Event Scheduler
SHOW VARIABLES LIKE 'event_scheduler';

-- SHOW VARIABLES LIKE 'event_scheduler';

DROP EVENT IF EXISTS ev_daily_low_stock_check;

DELIMITER $$

CREATE EVENT ev_daily_low_stock_check
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
ON COMPLETION PRESERVE
ENABLE
DO
BEGIN
    CALL sp_check_low_stock();
END$$

DELIMITER ;



SET SQL_SAFE_UPDATES = 0;
CALL sp_check_low_stock();
SHOW EVENTS FROM shopsphere;
SHOW VARIABLES LIKE 'event_scheduler';


-- This is the query we'll eventually connect to Power BI: ==================================================
SELECT
    p.product_name,
    c.category_name,
    i.quantity AS available_stock,
    i.reorder_level,
    CASE
        WHEN i.quantity = 0 THEN 'OUT OF STOCK'
        WHEN i.quantity <= i.reorder_level THEN 'LOW STOCK'
        ELSE 'IN STOCK'
    END AS stock_status
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
JOIN categories c
    ON p.category_id = c.category_id
ORDER BY i.quantity ASC;

-- ==============================================================================
-- Data Integrity and Database Security

-- Products without inventory records
SELECT
    p.product_id,
    p.product_name
FROM products p
LEFT JOIN inventory i
    ON p.product_id = i.product_id
WHERE i.product_id IS NULL;

-- Orders without order items
SELECT
    o.order_id,
    o.customer_id,
    o.total_amount,
    o.order_status
FROM orders o
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

-- Order totals versus item totals
SELECT
    o.order_id,
    o.total_amount AS order_total,
    SUM(oi.quantity * oi.unit_price) AS item_total,
    o.total_amount - SUM(oi.quantity * oi.unit_price)
        AS difference
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    o.total_amount
HAVING ABS(difference) > 0.01;

-- Payments greater than order amounts
SELECT
    o.order_id,
    o.total_amount,
    SUM(
        CASE
            WHEN p.payment_status = 'SUCCESS'
            THEN p.amount
            ELSE 0
        END
    ) AS successful_payments
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY o.order_id, o.total_amount
HAVING successful_payments > o.total_amount;

-- Check inventory consistency
SELECT
    p.product_id,
    p.product_name,
    i.quantity,
    i.reorder_level,
    CASE
        WHEN i.quantity < 0 THEN 'INVALID STOCK'
        WHEN i.quantity = 0 THEN 'OUT OF STOCK'
        WHEN i.quantity <= i.reorder_level THEN 'LOW STOCK'
        ELSE 'NORMAL'
    END AS inventory_status
FROM products p
JOIN inventory i
    ON p.product_id = i.product_id
ORDER BY i.quantity;

-- Create a reusable data quality view
-- Instead of repeatedly writing the inventory checks, we'll create a reporting view.

USE shopsphere;

CREATE OR REPLACE VIEW vw_inventory_quality AS
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    i.quantity,
    i.reorder_level,
    CASE
        WHEN i.quantity < 0 THEN 'INVALID'
        WHEN i.quantity = 0 THEN 'OUT OF STOCK'
        WHEN i.quantity <= i.reorder_level THEN 'LOW STOCK'
        ELSE 'NORMAL'
    END AS stock_status
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
JOIN inventory i
    ON p.product_id = i.product_id;
    
    SELECT *
FROM vw_inventory_quality;

-- =============================================================================================
-- Prepare a database security user
CREATE USER IF NOT EXISTS
'powerbi_reader'@'localhost'
IDENTIFIED BY 'ChangeThis_StrongPassword_2026!';

-- Give it read-only access:
GRANT SELECT
ON shopsphere.*
TO 'powerbi_reader'@'localhost';

SHOW GRANTS FOR 'powerbi_reader'@'localhost';


-- ===============================================================================
-- Database Performance Optimization =============================================
-- Check existing indexes

USE shopsphere;

SHOW INDEX FROM customers;
SHOW INDEX FROM products;
SHOW INDEX FROM orders;
SHOW INDEX FROM order_items;
SHOW INDEX FROM inventory;
SHOW INDEX FROM payments;

-- Create performance indexes

USE shopsphere;

-- Customer searches
CREATE INDEX idx_customers_registration
ON customers(registration_date);

CREATE INDEX idx_customers_status
ON customers(account_status);

-- Product filtering
CREATE INDEX idx_products_category_status
ON products(category_id, product_status);

-- Order reporting
CREATE INDEX idx_orders_customer_date
ON orders(customer_id, order_date);

CREATE INDEX idx_orders_status_date
ON orders(order_status, order_date);

-- Order item reporting
CREATE INDEX idx_order_items_product
ON order_items(product_id);

-- Payment reporting
CREATE INDEX idx_payments_order_status
ON payments(order_id, payment_status);

-- Stock movement analysis
CREATE INDEX idx_stock_product_date
ON stock_movements(product_id, movement_date);

-- Audit history
CREATE INDEX idx_audit_table_record
ON audit_logs(table_name, record_id);

-- ======Let's analyze an order-history query.
EXPLAIN
SELECT
    order_id,
    customer_id,
    order_date,
    total_amount
FROM orders
WHERE customer_id = 1
ORDER BY order_date DESC;

EXPLAIN
SELECT
    order_id,
    customer_id,
    order_date,
    total_amount
FROM orders
WHERE customer_id = 1
ORDER BY order_date DESC;


-- Analyze a sales query
EXPLAIN
SELECT
    o.customer_id,
    SUM(oi.quantity * oi.unit_price) AS sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'DELIVERED'
GROUP BY o.customer_id;


SHOW INDEX FROM orders;
SHOW INDEX FROM order_items;
SHOW INDEX FROM products;
SHOW INDEX FROM stock_movements;


-- =====================================================
-- Create the sales reporting view

USE shopsphere;

CREATE OR REPLACE VIEW vw_powerbi_sales AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,

    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,

    p.product_id,
    p.product_name,
    cat.category_name,

    oi.quantity,
    oi.unit_price,

    (oi.quantity * oi.unit_price) AS gross_amount,

    CASE
        WHEN oi.line_total > 0 THEN oi.discount_amount
        ELSE 0
    END AS discount_amount,

    CASE
        WHEN oi.line_total > 0 THEN oi.tax_amount
        ELSE 0
    END AS tax_amount,

    CASE
        WHEN oi.line_total > 0 THEN oi.line_total
        ELSE oi.quantity * oi.unit_price
    END AS reporting_sales_amount,

    CASE
        WHEN oi.line_total > 0 THEN 'CALCULATED'
        ELSE 'LEGACY_ESTIMATE'
    END AS financial_data_status

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
JOIN categories cat
    ON p.category_id = cat.category_id;
    
    -- Create the order reporting view===================================
    

USE shopsphere;

CREATE OR REPLACE VIEW vw_powerbi_orders AS
SELECT
    o.order_id,
    o.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_date,
    o.order_status,
    o.total_amount AS stored_order_total,

    COALESCE(s.item_count, 0) AS total_items,
    COALESCE(s.units_sold, 0) AS total_units,

    COALESCE(s.reporting_sales_amount, 0)
        AS calculated_items_total,

    COALESCE(pay.successful_payment, 0)
        AS successful_payment_amount,

    COALESCE(pay.payment_count, 0)
        AS payment_count

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(quantity) AS units_sold,
        SUM(
            CASE
                WHEN line_total > 0 THEN line_total
                ELSE quantity * unit_price
            END
        ) AS reporting_sales_amount
    FROM order_items
    GROUP BY order_id
) s
    ON o.order_id = s.order_id

LEFT JOIN (
    SELECT
        order_id,
        SUM(
            CASE
                WHEN payment_status = 'SUCCESS'
                THEN amount
                ELSE 0
            END
        ) AS successful_payment,
        COUNT(*) AS payment_count
    FROM payments
    GROUP BY order_id
) pay
    ON o.order_id = pay.order_id;
    
    SELECT *
FROM vw_powerbi_orders;


-- ============== Create the customer reporting view

CREATE OR REPLACE VIEW vw_powerbi_customers AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.registration_date,
    c.account_status,

    COUNT(DISTINCT
        CASE
            WHEN o.order_status <> 'CANCELLED'
            THEN o.order_id
        END
    ) AS total_orders,

    COALESCE(
        SUM(
            CASE
                WHEN o.order_status <> 'CANCELLED'
                THEN
                    CASE
                        WHEN oi.line_total > 0
                        THEN oi.line_total
                        ELSE oi.quantity * oi.unit_price
                    END
                ELSE 0
            END
        ), 0
    ) AS customer_spending,

    CASE
        WHEN COUNT(DISTINCT
            CASE
                WHEN o.order_status <> 'CANCELLED'
                THEN o.order_id
            END
        ) > 1 THEN 'REPEAT CUSTOMER'
        WHEN COUNT(DISTINCT
            CASE
                WHEN o.order_status <> 'CANCELLED'
                THEN o.order_id
            END
        ) = 1 THEN 'ONE-TIME CUSTOMER'
        ELSE 'NO ORDERS'
    END AS customer_type

FROM customers c

LEFT JOIN orders o
    ON c.customer_id = o.customer_id

LEFT JOIN order_items oi
    ON o.order_id = oi.order_id

GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.registration_date,
    c.account_status;
    
    -- Create the product performance view
    
CREATE OR REPLACE VIEW vw_powerbi_products AS
SELECT
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    p.price,
    p.product_status,

    COALESCE(SUM(
        CASE
            WHEN o.order_status <> 'CANCELLED'
            THEN oi.quantity
            ELSE 0
        END
    ), 0) AS total_units_sold,

    COALESCE(SUM(
        CASE
            WHEN o.order_status <> 'CANCELLED'
            THEN
                CASE
                    WHEN oi.line_total > 0
                    THEN oi.line_total
                    ELSE oi.quantity * oi.unit_price
                END
            ELSE 0
        END
    ), 0) AS product_sales_amount,

    COUNT(DISTINCT
        CASE
            WHEN o.order_status <> 'CANCELLED'
            THEN o.order_id
        END
    ) AS number_of_orders

FROM products p

JOIN categories c
    ON p.category_id = c.category_id

LEFT JOIN order_items oi
    ON p.product_id = oi.product_id

LEFT JOIN orders o
    ON oi.order_id = o.order_id

GROUP BY
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    p.price,
    p.product_status;
    
    -- Create the payment reporting view
CREATE OR REPLACE VIEW vw_powerbi_payments AS
SELECT
    pay.payment_id,
    pay.order_id,
    o.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_date,
    pay.payment_method,
    pay.payment_date,
    pay.amount,
    pay.payment_status,
    pay.transaction_reference
FROM payments pay
JOIN orders o
    ON pay.order_id = o.order_id
JOIN customers c
    ON o.customer_id = c.customer_id;
    
     -- Create the inventory reporting view===================
     
CREATE OR REPLACE VIEW vw_powerbi_inventory AS
SELECT
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    i.quantity,
    i.reorder_level,

    CASE
        WHEN i.quantity = 0 THEN 'OUT OF STOCK'
        WHEN i.quantity <= i.reorder_level THEN 'LOW STOCK'
        ELSE 'IN STOCK'
    END AS stock_status,

    COALESCE(a.open_alerts, 0) AS open_alerts

FROM products p

JOIN categories c
    ON p.category_id = c.category_id

JOIN inventory i
    ON p.product_id = i.product_id

LEFT JOIN (
    SELECT
        product_id,
        COUNT(*) AS open_alerts
    FROM low_stock_alerts
    WHERE alert_status = 'OPEN'
    GROUP BY product_id
) a
    ON p.product_id = a.product_id;
    
    
    -- Verify all six views ===========
    SELECT * FROM vw_powerbi_sales LIMIT 10;

SELECT * FROM vw_powerbi_orders LIMIT 10;

SELECT * FROM vw_powerbi_customers LIMIT 10;

SELECT * FROM vw_powerbi_products LIMIT 10;

SELECT * FROM vw_powerbi_payments LIMIT 10;

SELECT * FROM vw_powerbi_inventory LIMIT 10;

SHOW FULL TABLES
WHERE Table_type = 'VIEW';


-- Check whether all six views contain records====================================
SELECT 'Sales' AS view_name, COUNT(*) AS total_records
FROM vw_powerbi_sales

UNION ALL

SELECT 'Orders', COUNT(*)
FROM vw_powerbi_orders

UNION ALL

SELECT 'Customers', COUNT(*)
FROM vw_powerbi_customers

UNION ALL

SELECT 'Products', COUNT(*)
FROM vw_powerbi_products

UNION ALL

SELECT 'Payments', COUNT(*)
FROM vw_powerbi_payments

UNION ALL

SELECT 'Inventory', COUNT(*)
FROM vw_powerbi_inventory;


