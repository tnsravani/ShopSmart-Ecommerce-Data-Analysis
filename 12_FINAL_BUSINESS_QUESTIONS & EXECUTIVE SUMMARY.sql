-- 11.1 TOP 5 CUSTOMERS BY NET SALES
use shopsmart;
SELECT
    o.CustomerID,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct,0) / 100)), 2
    ) AS Net_Sales

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY o.CustomerID
ORDER BY Net_Sales DESC
LIMIT 5;

-- 11.2A HIGHEST-SELLING PRODUCT
SELECT
    p.ProductID,
    p.ProductName,
    SUM(oi.Quantity) AS Total_Quantity_Sold,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct,0) / 100)), 2
    ) AS Net_Sales

FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY p.ProductID, p.ProductName
ORDER BY Total_Quantity_Sold DESC
LIMIT 1;

-- 11.2B HIGHEST-SELLING CATEGORY

SELECT
    p.Category,
    SUM(oi.Quantity) AS Total_Quantity_Sold,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
       (1 - COALESCE(oi.DiscountPct,0) / 100)), 2
    ) AS Net_Sales

FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY p.Category
ORDER BY Net_Sales DESC
LIMIT 1;
 -- 11.3 HIGH-FREQUENCY LOW-VALUE CUSTOMERS

WITH Customer_Summary AS
(
    SELECT
        o.CustomerID,
        COUNT(DISTINCT o.OrderID) AS Total_Orders,
        ROUND(
            SUM(oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct,0) / 100)), 2
        ) AS Net_Sales

    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY o.CustomerID
)

SELECT
    CustomerID,
    Total_Orders,
    Net_Sales

FROM Customer_Summary

WHERE Total_Orders >
      (SELECT AVG(Total_Orders) FROM Customer_Summary)

AND Net_Sales <
    (SELECT AVG(Net_Sales) FROM Customer_Summary)

ORDER BY Total_Orders DESC;

-- 11.4 FREQUENTLY SOLD BUT LOW-REVENUE PRODUCTS

WITH Product_Summary AS
(
    SELECT
        p.ProductID,
        p.ProductName,
        SUM(oi.Quantity) AS Total_Quantity,
        ROUND(
            SUM(oi.Quantity * oi.UnitPrice *
           (1 - COALESCE(oi.DiscountPct,0) / 100)), 2
        ) AS Net_Sales

    FROM products p
    JOIN order_items oi
        ON p.ProductID = oi.ProductID
    JOIN orders o
        ON oi.OrderID = o.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY p.ProductID, p.ProductName
)

SELECT
    ProductID,
    ProductName,
    Total_Quantity,
    Net_Sales

FROM Product_Summary

WHERE Total_Quantity >
      (SELECT AVG(Total_Quantity) FROM Product_Summary)

AND Net_Sales <
    (SELECT AVG(Net_Sales) FROM Product_Summary)

ORDER BY Total_Quantity DESC;


-- 11.5 OVERALL ORDER CANCELLATION RATE

SELECT
    COUNT(*) AS Total_Orders,

    SUM(
        CASE
            WHEN OrderStatus = 'Cancelled' THEN 1
            ELSE 0
        END
    ) AS Cancelled_Orders,

    ROUND(
        SUM(
            CASE
                WHEN OrderStatus = 'Cancelled' THEN 1
                ELSE 0
            END
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS Cancellation_Rate_Percentage

FROM orders;
-- 11.6 MOST FREQUENTLY USED PAYMENT METHOD

SELECT
    PaymentMethod,
    COUNT(*) AS Total_Orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders),
        2
    ) AS Usage_Percentage

FROM orders

GROUP BY PaymentMethod
ORDER BY Total_Orders DESC;
-- 11.7 HIGHEST-SALES CITY ANALYSIS

USE shopsmart;

SELECT
    c.City,
    c.State,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity_Sold,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Delivered_Net_Revenue

FROM customers c

JOIN orders o
    ON c.CustomerID = o.CustomerID

JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY
    c.City,
    c.State

ORDER BY
    Delivered_Net_Revenue DESC

LIMIT 1;

-- 11.8 FINAL EXECUTIVE SUMMARY

WITH Order_Summary AS
(
    SELECT
        COUNT(*) AS Total_Orders,

        SUM(
            CASE WHEN OrderStatus = 'Delivered'
            THEN 1 ELSE 0 END
        ) AS Delivered_Orders,

        SUM(
            CASE WHEN OrderStatus = 'Cancelled'
            THEN 1 ELSE 0 END
        ) AS Cancelled_Orders

    FROM orders
),

Sales_Summary AS
(
    SELECT
        ROUND(
            SUM(oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct,0) / 100)), 2
        ) AS Delivered_Net_Sales,

        SUM(oi.Quantity) AS Delivered_Units

    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.OrderStatus = 'Delivered'
)

SELECT
    'Total Orders' AS Business_KPI,
    CAST(Total_Orders AS DECIMAL(18,2)) AS KPI_Value
FROM Order_Summary

UNION ALL

SELECT
    'Delivered Orders',
    CAST(Delivered_Orders AS DECIMAL(18,2))
FROM Order_Summary

UNION ALL

SELECT
    'Cancelled Orders',
    CAST(Cancelled_Orders AS DECIMAL(18,2))
FROM Order_Summary

UNION ALL

SELECT
    'Cancellation Rate (%)',
    ROUND(
        Cancelled_Orders * 100.0 /
        NULLIF(Total_Orders, 0), 2
    )
FROM Order_Summary

UNION ALL

SELECT
    'Delivered Net Sales',
    Delivered_Net_Sales
FROM Sales_Summary

UNION ALL

SELECT
    'Delivered Units Sold',
    CAST(Delivered_Units AS DECIMAL(18,2))
FROM Sales_Summary;