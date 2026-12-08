 -- 10.1 Existing Index Analysis

SHOW INDEX FROM orders;
 SHOW INDEX FROM order_items;
 -- 10.2A Index on CustomerID

CREATE INDEX idx_orders_customer
ON orders(CustomerID);
 -- 10.2B Index on ProductID

CREATE INDEX idx_orderitems_product
ON order_items(ProductID);
 EXPLAIN
SELECT
    CustomerID,
    COUNT(*) AS Total_Orders
FROM orders
WHERE CustomerID = 1
GROUP BY CustomerID;
 EXPLAIN
SELECT
    ProductID,
    SUM(Quantity) AS Total_Quantity
FROM order_items
WHERE ProductID = 1
GROUP BY ProductID;
SHOW FULL TABLES WHERE Table_type = 'VIEW';
SHOW PROCEDURE STATUS WHERE Db = 'shopsmart';
 

-- 10.5 EXPLAIN CUSTOMER ORDERS QUERY

EXPLAIN
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    OrderStatus

FROM orders

WHERE CustomerID = 1;

-- 10.5C EXPLAIN PRODUCT SALES QUERY


EXPLAIN
SELECT
    ProductID,
    SUM(Quantity) AS Total_Quantity

FROM order_items

WHERE ProductID = 1

GROUP BY ProductID;
-- 10.5D EXPLAIN CUSTOMER ORDER JOIN


EXPLAIN
SELECT
    o.CustomerID,
    COUNT(*) AS Total_Orders

FROM orders o

JOIN customers c
    ON o.CustomerID = c.CustomerID

GROUP BY o.CustomerID;