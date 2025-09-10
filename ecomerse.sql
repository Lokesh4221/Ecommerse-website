-- 1. Create the Database
CREATE DATABASE IF NOT EXISTS EcommerceDB;
USE EcommerceDB;

-- 2. Customer Table
CREATE TABLE IF NOT EXISTS Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone_no VARCHAR(10) UNIQUE NOT NULL CHECK (phone_no REGEXP '^[6-9][0-9]{9}$'),
    address TEXT NOT NULL,
    registration_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 3. Category Table
CREATE TABLE IF NOT EXISTS Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    parent_category_id INT DEFAULT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_category_id) REFERENCES Category(category_id) ON DELETE SET NULL
);

-- 4. Product Table
CREATE TABLE IF NOT EXISTS Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    category_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES Category(category_id) ON DELETE CASCADE
);

-- 5. Shopping Cart Table
CREATE TABLE IF NOT EXISTS ShoppingCart (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE
);

-- 6. Cart Items Table
CREATE TABLE IF NOT EXISTS CartItems (
    cart_items_id INT AUTO_INCREMENT PRIMARY KEY,
    cart_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    added_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (cart_id) REFERENCES ShoppingCart(cart_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- 7. Orders Table
CREATE TABLE IF NOT EXISTS Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL CHECK (total_amount >= 0),
    status ENUM('Pending', 'Shipped', 'Delivered', 'Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE
);

-- 8. Order Details Table
CREATE TABLE IF NOT EXISTS OrderDetails (
    order_details_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    price_per_unit DECIMAL(10,2) NOT NULL CHECK (price_per_unit >= 0),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- 9. Shipping Address Table
CREATE TABLE IF NOT EXISTS ShippingAddress (
    shipping_address_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    full_address TEXT NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    pincode VARCHAR(6) NOT NULL CHECK (pincode REGEXP '^[1-9][0-9]{5}$'),
    added_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);

-- 10. Payment Table
CREATE TABLE IF NOT EXISTS Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    amount_paid DECIMAL(10,2) NOT NULL CHECK (amount_paid >= 0),
    payment_method ENUM('UPI', 'Credit Card', 'Debit Card', 'Net Banking', 'Cash on Delivery') NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);

-- 11. Useful Indexes
CREATE INDEX idx_customer_email ON Customer(email);
CREATE INDEX idx_product_name ON Product(name);
CREATE INDEX idx_order_status ON Orders(status);
CREATE INDEX idx_order_date ON Orders(order_date);
CREATE INDEX idx_payment_date ON Payment(payment_date);

INSERT INTO Customer (first_name, last_name, email, password, phone_no, address)
VALUES 
('Amit', 'Sharma', 'amit.sharma@example.com', 'pass123', '9876543210', 'Mumbai, Maharashtra'),
('Priya', 'Patel', 'priya.patel@example.com', 'secure456', '8765432109', 'Ahmedabad, Gujarat'),
('Rahul', 'Verma', 'rahul.verma@example.com', 'rahulpass', '7654321098', 'Delhi, India');

INSERT INTO Category (name, parent_category_id)
VALUES 
('Electronics', NULL),
('Clothing', NULL),
('Mobiles', 1),
('Laptops', 1),
('Men', 2),
('Women', 2);

INSERT INTO ShoppingCart (customer_id)
VALUES (1), (2), (3);

INSERT INTO CartItems (cart_id, product_id, quantity)
VALUES 
(1, 3, 2),
(2, 1, 1),
(3, 2, 1);

INSERT INTO Orders (customer_id, order_date, total_amount, status)
VALUES 
(1, '2025-03-05 10:30:00', 1398.00, 'Pending'),
(2, '2025-03-05 11:00:00', 79999.00, 'Shipped'),
(3, '2025-03-05 11:30:00', 125000.00, 'Delivered');

INSERT INTO OrderDetails (order_id, product_id, quantity, price_per_unit)
VALUES 
(1, 3, 2, 699.00),
(2, 1, 1, 79999.00),
(3, 2, 1, 125000.00);

INSERT INTO ShippingAddress (order_id, full_address, city, state, pincode)
VALUES 
(1, '123 MG Road', 'Mumbai', 'Maharashtra', '400001'),
(2, '456 CG Road', 'Ahmedabad', 'Gujarat', '380009'),
(3, '789 Connaught Place', 'Delhi', 'Delhi', '110001');

INSERT INTO Payment (order_id, payment_date, amount_paid, payment_method)
VALUES 
(1, '2025-03-05 10:45:00', 1398.00, 'UPI'),
(2, '2025-03-05 11:15:00', 79999.00, 'Credit Card'),
(3, '2025-03-05 11:45:00', 125000.00, 'Debit Card');

INSERT INTO Product (name, description, price, stock_quantity, category_id)
VALUES 
('iPhone 14', 'Latest Apple iPhone 14', 79999.00, 50, 3),
('Dell XPS 15', 'High-end laptop', 125000.00, 30, 4),
('Men\'s T-Shirt', 'Cotton T-shirt', 699.00, 100, 5),
('Women\'s Kurti', 'Ethnic wear', 1299.00, 80, 6);





SELECT * FROM Customer;
SELECT * FROM Product;
SELECT * FROM Category;
SELECT * FROM ShoppingCart;
SELECT * FROM Orders;
SELECT * FROM Payment;
SELECT * FROM ShippingAddress;

-- Delete related orders, order details, and payments
DELETE FROM OrderDetails WHERE order_id IN (SELECT order_id FROM Orders WHERE customer_id = ?);
DELETE FROM Orders WHERE customer_id = ?;
DELETE FROM Payment WHERE order_id IN (SELECT order_id FROM Orders WHERE customer_id = ?);

-- Delete shopping cart
DELETE FROM ShoppingCart WHERE customer_id = ?;

-- Finally, delete the customer
DELETE FROM Customer WHERE customer_id = ?;


UPDATE Customer
SET first_name = 'Amit', last_name = 'Sharma', email = 'amit.newemail@example.com', phone_no = '9876543211', address = 'New Mumbai, Maharashtra'
WHERE customer_id = ?;

UPDATE Orders
SET status = 'Shipped'
WHERE order_id = ?;
