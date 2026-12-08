create database shopsmart;
use shopsmart;
CREATE TABLE customers (
 CustomerID INT PRIMARY KEY,
 CustomerName VARCHAR(100),
 City VARCHAR(50),
 State VARCHAR(50),
 SignupDate DATE,
 CustomerSegment VARCHAR(20)
);

CREATE TABLE products (
 ProductID INT PRIMARY KEY,
 ProductName VARCHAR(100),
 Category VARCHAR(50),
 SubCategory VARCHAR(50),
 SellingPrice DECIMAL(12,2),
 UnitCost DECIMAL(12,2)
);

CREATE TABLE orders (
 OrderID INT PRIMARY KEY,
 CustomerID INT,
 OrderDate DATE,
 PaymentMethod VARCHAR(30),
 OrderStatus VARCHAR(30),
 FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID)
);

CREATE TABLE order_items (
 OrderItemID INT PRIMARY KEY,
 OrderID INT,
 ProductID INT,
 Quantity INT,
 UnitPrice DECIMAL(12,2),
 DiscountPct DECIMAL(5,2),
 FOREIGN KEY (OrderID) REFERENCES orders(OrderID),
 FOREIGN KEY (ProductID) REFERENCES products(ProductID)
);

-- Import the four CSV files using MySQL Workbench's Table Data Import Wizard.
