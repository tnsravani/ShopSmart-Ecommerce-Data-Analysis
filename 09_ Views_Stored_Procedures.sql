 -- 11.1 CREATE CUSTOMER SALES VIEW

USE shopsmart;

CREATE OR REPLACE VIEW vw_customer_sales AS
SELECT
    c.CustomerID,
    c.CustomerName,
    c.City,
    c.State,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    COALESCE(SUM(oi.Quantity), 0) AS Total_Quantity,

    ROUND(
        COALESCE(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ), 0
        ), 2
    ) AS Total_Net_Sales

FROM customers c

LEFT JOIN orders o
    ON c.CustomerID = o.CustomerID
    AND o.OrderStatus = 'Delivered'

LEFT JOIN order_items oi
    ON o.OrderID = oi.OrderID

GROUP BY
    c.CustomerID,
    c.CustomerName,
    c.City,
    c.State;
    SELECT * FROM vw_customer_sales;
 -- 11.2 CREATE PRODUCT SALES VIEW

CREATE OR REPLACE VIEW vw_product_sales AS

SELECT
    p.ProductID,
    p.ProductName,
    p.Category,

    COALESCE(
        SUM(
            CASE
                WHEN o.OrderID IS NOT NULL
                THEN oi.Quantity
                ELSE 0
            END
        ), 0
    ) AS Total_Quantity_Sold,

    ROUND(
        COALESCE(
            SUM(
                CASE
                    WHEN o.OrderID IS NOT NULL
                    THEN oi.Quantity * oi.UnitPrice *
                         (1 - COALESCE(oi.DiscountPct, 0) / 100)
                    ELSE 0
                END
            ), 0
        ), 2
    ) AS Total_Net_Sales

FROM products p

LEFT JOIN order_items oi
    ON p.ProductID = oi.ProductID

LEFT JOIN orders o
    ON oi.OrderID = o.OrderID
    AND o.OrderStatus = 'Delivered'

GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category;
    SELECT * FROM vw_product_sales;
     -- 12.1Returns customer orders across all order statuses.
-- Order_Net_Sales is not restricted to delivered orders.

DROP PROCEDURE IF EXISTS sp_customer_orders;

DELIMITER //

CREATE PROCEDURE sp_customer_orders(
    IN p_CustomerID INT
)
BEGIN
    SELECT
        o.OrderID,
        o.CustomerID,
        o.OrderDate,
        o.PaymentMethod,
        o.OrderStatus,

        ROUND(
            COALESCE(
                SUM(
                    oi.Quantity * oi.UnitPrice *
                    (1 - COALESCE(oi.DiscountPct, 0) / 100)
                ), 0
            ), 2
        ) AS Order_Net_Sales

    FROM orders o

    LEFT JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.CustomerID = p_CustomerID

    GROUP BY
        o.OrderID,
        o.CustomerID,
        o.OrderDate,
        o.PaymentMethod,
        o.OrderStatus

    ORDER BY o.OrderDate;

END //

DELIMITER ;
 
 -- 12.2 CUSTOMER SALES OUT PARAMETER PROCEDURE

DROP PROCEDURE IF EXISTS sp_customer_sales_out;

DELIMITER //

CREATE PROCEDURE sp_customer_sales_out(
    IN p_CustomerID INT,
    OUT p_Total_Sales DECIMAL(15,2)
)
BEGIN

    SELECT
        COALESCE(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ), 0
        )

    INTO p_Total_Sales

    FROM orders o

    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.CustomerID = p_CustomerID
      AND o.OrderStatus = 'Delivered';

END //

DELIMITER ;
 CALL sp_customer_sales_out(1, @customer_sales);

SELECT @customer_sales AS Customer_Total_Sales;
 -- 12.3 CATEGORY SALES PROCEDURE

DROP PROCEDURE IF EXISTS sp_category_sales;

DELIMITER //

CREATE PROCEDURE sp_category_sales(
    IN p_Category VARCHAR(100)
)
BEGIN

    SELECT
        p.Category,

        COUNT(DISTINCT o.OrderID) AS Total_Orders,

        SUM(oi.Quantity) AS Total_Quantity_Sold,

        ROUND(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ), 2
        ) AS Total_Net_Sales

    FROM products p

    JOIN order_items oi
        ON p.ProductID = oi.ProductID

    JOIN orders o
        ON oi.OrderID = o.OrderID

    WHERE p.Category = p_Category
      AND o.OrderStatus = 'Delivered'

    GROUP BY p.Category;

END //

DELIMITER ;
 CALL sp_category_sales('Electronics');
 SHOW FULL TABLES
WHERE Table_type = 'VIEW';
 SHOW PROCEDURE STATUS
WHERE Db = 'shopsmart';