-- ============================================
-- SHOPSMART SQL PROJECT
-- SECTION 02: DATA QUALITY CHECKS
-- ============================================
-- 2.1 CHECK NULL AND EMPTY VALUES IN CUSTOMERS
SELECT *
FROM customers
WHERE CustomerID IS NULL
   OR CustomerName IS NULL
   OR CustomerName = ''
   OR City IS NULL
   OR State IS NULL;
   -- 2.2 CHECK NULL AND EMPTY VALUES IN PRODUCTS

SELECT *
FROM products
WHERE ProductID IS NULL
   OR ProductName IS NULL
   OR ProductName = ''
   OR Category IS NULL
   OR SubCategory IS NULL
   OR SellingPrice IS NULL
   OR UnitCost IS NULL;
   -- 2.3 CHECK NULL VALUES IN ORDERS

SELECT *
FROM orders
WHERE OrderID IS NULL
   OR CustomerID IS NULL
   OR OrderDate IS NULL
   OR OrderStatus IS NULL
   OR PaymentMethod IS NULl;
-- 2.4 CHECK NULL VALUES IN ORDER_ITEMS

SELECT *
FROM order_items
WHERE OrderItemID IS NULL
   OR OrderID IS NULL
   OR ProductID IS NULL
   OR Quantity IS NULL
   OR UnitPrice IS NULL;
   
   -- 2.5 CHECK DUPLICATE CUSTOMER IDs

SELECT
    CustomerID,
    COUNT(*) AS duplicate_count
FROM customers
GROUP BY CustomerID
HAVING COUNT(*) > 1;

   -- 2.6 CHECK DUPLICATE PRODUCT IDs

SELECT
    ProductID,
    COUNT(*) AS duplicate_count
FROM products
GROUP BY ProductID
HAVING COUNT(*) > 1;
   
   -- 2.7 CHECK DUPLICATE ORDER IDs

SELECT
    OrderID,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY OrderID
HAVING COUNT(*) > 1;
 -- 2.8 CHECK DUPLICATE ORDERITEM IDs

SELECT
    OrderItemID,
    COUNT(*) AS duplicate_count
FROM order_items
GROUP BY OrderItemID
HAVING COUNT(*) > 1;
 -- 2.9 CHECK ORDER STATUS VALUES

SELECT DISTINCT OrderStatus
FROM orders;
 
 -- 2.10 CHECK INVALID QUANTITY AND UNIT PRICE

SELECT *
FROM order_items
WHERE Quantity <= 0
   OR UnitPrice <= 0;
 -- 2.11 CHECK INVALID DISCOUNT PERCENTAGE

SELECT *
FROM order_items
WHERE DiscountPct < 0
   OR DiscountPct > 100;
 -- 2.12 CHECK INVALID ORDERID REFERENCES

SELECT oi.*
FROM order_items oi
LEFT JOIN orders o
    ON oi.OrderID = o.OrderID
WHERE o.OrderID IS NULL;
 -- 2.13 CHECK INVALID PRODUCTID REFERENCES

SELECT oi.*
FROM order_items oi
LEFT JOIN products p
    ON oi.ProductID = p.ProductID
WHERE p.ProductID IS NULL;
-- 2.14 FINAL RECORD COUNT SUMMARY

SELECT 'Customers' AS Table_Name,
       COUNT(*) AS Total_Records
FROM customers

UNION ALL

SELECT 'Products', COUNT(*)
FROM products

UNION ALL

SELECT 'Orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'Order_Items', COUNT(*)
FROM order_items;