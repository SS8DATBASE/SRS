CREATE DATABASE STORE_MANAGEMENT;
USE STORE_MANAGEMENT;

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    gender BIT NOT NULL,
    birth_date DATE NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    customer_type ENUM('VIP','THUONG') DEFAULT 'THUONG'
);

CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK(price >= 0),
    stock INT DEFAULT 0,
    category_id INT NOT NULL,

    CONSTRAINT fk_product_category
    FOREIGN KEY (category_id)
    REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(12,2) DEFAULT 0,

    CONSTRAINT fk_order_customer
    FOREIGN KEY (customer_id)
    REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK(quantity > 0),
    price_at_purchase DECIMAL(10,2) NOT NULL,

    PRIMARY KEY(order_id, product_id),

    CONSTRAINT fk_detail_order
    FOREIGN KEY(order_id)
    REFERENCES Orders(order_id),

    CONSTRAINT fk_detail_product
    FOREIGN KEY(product_id)
    REFERENCES Product(product_id)
);

INSERT INTO Customer(full_name, gender, birth_date, email, customer_type)
VALUES
('Nguyen Van A', 1, '2000-05-10', 'a@gmail.com', 'VIP'),
('Tran Thi B', 0, '2003-08-15', 'b@gmail.com', 'THUONG'),
('Le Van C', 1, '1998-02-20', 'c@gmail.com', 'VIP'),
('Pham Thi D', 0, '2005-11-25', 'd@gmail.com', 'THUONG'),
('Hoang Van E', 1, '2001-01-30', 'e@gmail.com', 'VIP');

INSERT INTO Category(category_name)
VALUES
('Dien tu'),
('Thoi trang'),
('Gia dung'),
('Sach'),
('My pham');

INSERT INTO Product(product_name, price, stock, category_id)
VALUES
('IPhone 15', 30000000, 10, 1),
('Laptop Dell', 25000000, 5, 1),
('Ao Hoodie', 500000, 20, 2),
('Noi Chien Khong Dau', 2000000, 8, 3),
('Son Moi', 300000, 15, 5),
('Quan Jean', 700000, 12, 2);

INSERT INTO Orders(customer_id, order_date, total_amount)
VALUES
(1, '2026-01-10', 30500000),
(2, '2026-02-15', 500000),
(1, '2026-03-01', 25000000),
(3, '2026-03-20', 2000000),
(5, '2026-04-05', 30700000);

INSERT INTO Order_Detail(order_id, product_id, quantity, price_at_purchase)
VALUES
(1, 1, 1, 30000000),
(1, 5, 1, 300000),
(2, 3, 1, 500000),
(3, 2, 1, 25000000),
(4, 4, 1, 2000000),
(5, 1, 1, 30000000),
(5, 6, 1, 700000);

UPDATE Product
SET price = 32000000
WHERE product_id = 1;

UPDATE Customer
SET email = 'newemail@gmail.com'
WHERE customer_id = 2;

DELETE FROM Order_Detail
WHERE order_id = 2
AND product_id = 3;

SELECT 
    full_name AS 'Ho Ten',
    email AS 'Email',
    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nu'
    END AS 'Gioi Tinh'
FROM Customer;

SELECT 
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT 
    o.order_id,
    o.order_date,
    o.total_amount,
    c.full_name
FROM Orders o
INNER JOIN Customer c
ON o.customer_id = c.customer_id;

SELECT 
    c.category_name,
    COUNT(p.product_id) AS total_product
FROM Category c
INNER JOIN Product p
ON c.category_id = p.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT *
FROM Product
WHERE price > (
    SELECT AVG(price)
    FROM Product
);

SELECT *
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM Orders
);

SELECT 
    c.category_name,
    SUM(od.quantity * od.price_at_purchase) AS revenue
FROM Category c
INNER JOIN Product p
ON c.category_id = p.category_id
INNER JOIN Order_Detail od
ON p.product_id = od.product_id
GROUP BY c.category_name
HAVING revenue > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT 
            SUM(od.quantity * od.price_at_purchase) AS total_revenue
        FROM Product p
        INNER JOIN Order_Detail od
        ON p.product_id = od.product_id
        GROUP BY p.category_id
    ) AS temp
);

SELECT *
FROM Product p1
WHERE price = (
    SELECT MAX(price)
    FROM Product p2
    WHERE p1.category_id = p2.category_id
);

SELECT full_name
FROM Customer
WHERE customer_type = 'VIP'
AND customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id = (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Dien tu'
            )
        )
    )
);