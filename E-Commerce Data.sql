CREATE DATABASE EcommerceDB;

USE EcommerceDB;

-- Customers Table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    Name VARCHAR(50),
    Email VARCHAR(100),
    City VARCHAR(50)
);

-- Products Table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Price DECIMAL(10,2),
    Stock INT
);

-- Orders Table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- OrderDetails Table
CREATE TABLE OrderDetails (
    DetailID INT PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
INSERT INTO Customers VALUES
(1, 'Amit', 'amit@gmail.com', 'Nagpur'),
(2, 'Neha', 'neha@gmail.com', 'Pune'),
(3, 'Rahul', 'rahul@gmail.com', 'Mumbai');

INSERT INTO Products VALUES
(101, 'Laptop', 50000, 10),
(102, 'Mobile', 20000, 20),
(103, 'Headphones', 2000, 50);

INSERT INTO Orders VALUES
(1001, 1, '2024-01-10'),
(1002, 2, '2024-02-15'),
(1003, 1, '2024-03-01');

INSERT INTO OrderDetails VALUES
(1, 1001, 101, 1),
(2, 1001, 103, 2),
(3, 1002, 102, 1),
(4, 1003, 101, 1);

SELECT * FROM Customers;

SELECT * FROM Products
WHERE Price > 20000;

SELECT Orders.*
FROM Orders
JOIN Customers
ON Orders.CustomerID = Customers.CustomerID
WHERE Customers.Name = 'Amit';

SELECT Customers.Name, Orders.OrderID, Orders.OrderDate
FROM Customers
JOIN Orders
ON Customers.CustomerID = Orders.CustomerID;

SELECT Products.ProductName, OrderDetails.Quantity
FROM Products
JOIN OrderDetails
ON Products.ProductID = OrderDetails.ProductID;

SELECT 
    Orders.OrderID,
    SUM(Products.Price * OrderDetails.Quantity) AS TotalAmount
FROM Orders
JOIN OrderDetails
ON Orders.OrderID = OrderDetails.OrderID
JOIN Products
ON Products.ProductID = OrderDetails.ProductID
GROUP BY Orders.OrderID;

SELECT 
    Products.ProductName,
    SUM(OrderDetails.Quantity) AS TotalSold
FROM Products
JOIN OrderDetails
ON Products.ProductID = OrderDetails.ProductID
GROUP BY Products.ProductName
ORDER BY TotalSold DESC
LIMIT 1;

SELECT 
    Customers.Name,
    COUNT(Orders.OrderID) AS TotalOrders
FROM Customers
JOIN Orders
ON Customers.CustomerID = Orders.CustomerID
GROUP BY Customers.Name
HAVING COUNT(Orders.OrderID) > 1;

CREATE VIEW OrderSummary AS
SELECT 
    Orders.OrderID,
    Customers.Name,
    Products.ProductName,
    OrderDetails.Quantity,
    Products.Price,
    (Products.Price * OrderDetails.Quantity) AS TotalPrice
FROM Orders
JOIN Customers
ON Orders.CustomerID = Customers.CustomerID
JOIN OrderDetails
ON Orders.OrderID = OrderDetails.OrderID
JOIN Products
ON Products.ProductID = OrderDetails.ProductID;
SELECT * FROM OrderSummary;

DELIMITER //

CREATE PROCEDURE GetCustomerOrders(IN CustID INT)
BEGIN
    SELECT 
        Orders.OrderID,
        Orders.OrderDate
    FROM Orders
    WHERE CustomerID = CustID;
END //

DELIMITER ;

CALL GetCustomerOrders(1);

DELIMITER //

CREATE TRIGGER ReduceStock
AFTER INSERT ON OrderDetails
FOR EACH ROW
BEGIN
    UPDATE Products
    SET Stock = Stock - NEW.Quantity
    WHERE ProductID = NEW.ProductID;
END //

DELIMITER ;
SELECT * FROM Products;