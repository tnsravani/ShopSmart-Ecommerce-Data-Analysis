-- 3 BUSINESS KPI ANALYSIS

USE shopsmart;

-- 3.1 OVERALL BUSINESS PERFORMANCE
SELECT
    (SELECT COUNT(*)
     FROM orders) AS Total_Orders,

    (SELECT COUNT(*)
     FROM customers) AS Total_Customers,

    (SELECT COUNT(DISTINCT CustomerID)
     FROM orders) AS Purchasing_Customers,

    (SELECT COUNT(*)
     FROM products) AS Total_Products,

    (SELECT SUM(Quantity)
     FROM order_items) AS Total_Quantity_Sold,

    (SELECT ROUND(SUM(Quantity * UnitPrice), 2)
     FROM order_items) AS Gross_Revenue,

    (SELECT ROUND(SUM(
        Quantity * UnitPrice *
        (1 - COALESCE(DiscountPct, 0) / 100)
    ), 2)
     FROM order_items) AS Net_Revenue_All_Statuses,

    (SELECT COUNT(*)
     FROM orders
     WHERE OrderStatus = 'Delivered') AS Delivered_Orders,

    (SELECT COUNT(*)
     FROM orders
     WHERE OrderStatus = 'Shipped') AS Shipped_Orders,

    (SELECT COUNT(*)
     FROM orders
     WHERE OrderStatus = 'Cancelled') AS Cancelled_Orders,

    (SELECT ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)
    ), 2)
     FROM order_items oi
     INNER JOIN orders o
        ON oi.OrderID = o.OrderID
     WHERE o.OrderStatus = 'Delivered'
    ) AS Delivered_Revenue;
    -- 3.2 AVERAGE ORDER VALUE (AOV) ANALYSIS

SELECT
    Order_Status,
    COUNT(*) AS Total_Orders,
    ROUND(SUM(Order_Revenue), 2) AS Total_Revenue,
    ROUND(AVG(Order_Revenue), 2) AS Average_Order_Value
FROM
(
    SELECT
        o.OrderID,
        o.OrderStatus AS Order_Status,
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Order_Revenue
    FROM orders o
    INNER JOIN order_items oi
        ON o.OrderID = oi.OrderID
    GROUP BY
        o.OrderID,
        o.OrderStatus
) AS Order_Summary
GROUP BY Order_Status
ORDER BY Total_Revenue DESC;
-- 3.3 ORDER CANCELLATION RATE ANALYSIS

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
        ) * 100.0 / COUNT(*),
        2
    ) AS Cancellation_Rate_Percentage,

    SUM(
        CASE
            WHEN OrderStatus = 'Delivered' THEN 1
            ELSE 0
        END
    ) AS Delivered_Orders,

    SUM(
        CASE
            WHEN OrderStatus = 'Shipped' THEN 1
            ELSE 0
        END
    ) AS Shipped_Orders

FROM orders;
 -- 3.4 ORDER STATUS REVENUE ANALYSIS

SELECT
    o.OrderStatus,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Net_Revenue,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) * 100 /
        (SELECT SUM(
            oi2.Quantity * oi2.UnitPrice *
            (1 - COALESCE(oi2.DiscountPct, 0) / 100)
         )
         FROM orders o2
         JOIN order_items oi2
           ON o2.OrderID = oi2.OrderID),
        2
    ) AS Revenue_Contribution_Percentage

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID

GROUP BY o.OrderStatus
ORDER BY Net_Revenue DESC;
 -- 3.5 SALES PERFORMANCE BY PAYMENT METHOD

SELECT
    o.PaymentMethod,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Total_Revenue,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) * 100 /
        (
            SELECT SUM(
                oi2.Quantity * oi2.UnitPrice *
                (1 - COALESCE(oi2.DiscountPct, 0) /100)
                 )
            FROM order_items oi2
        ), 2
    ) AS Revenue_Contribution_Percentage

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID

GROUP BY o.PaymentMethod
ORDER BY Total_Revenue DESC;
                -- 3.6 STATE-WISE SALES PERFORMANCE ANALYSIS

SELECT
    c.State,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Delivered_Revenue,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) * 100 /
        (
            SELECT SUM(
                oi2.Quantity * oi2.UnitPrice *
                (1 - COALESCE(oi2.DiscountPct, 0) / 100)
            )
            FROM orders o2
            JOIN order_items oi2
                ON o2.OrderID = oi2.OrderID
            WHERE o2.OrderStatus = 'Delivered'
        ), 2
    ) AS Revenue_Contribution_Percentage

FROM customers c
JOIN orders o
    ON c.CustomerID = o.CustomerID
JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.State
ORDER BY Delivered_Revenue DESC;
 -- 3.7 CITY-WISE SALES PERFORMANCE ANALYSIS

SELECT
    c.City,
    c.State,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Delivered_Revenue,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
             (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) * 100 /
        (
            SELECT SUM(
                oi2.Quantity * oi2.UnitPrice *
                (1 - COALESCE(oi2.DiscountPct, 0) / 100)
            )
            FROM orders o2
            JOIN order_items oi2
                ON o2.OrderID = oi2.OrderID
            WHERE o2.OrderStatus = 'Delivered'
        ), 2
    ) AS Revenue_Contribution_Percentage

FROM customers c
JOIN orders o
    ON c.CustomerID = o.CustomerID
JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.City, c.State
ORDER BY Delivered_Revenue DESC;
 -- 3.8 OVERALL BUSINESS PROFIT ANALYSIS


SELECT
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)),
        2
    ) AS Total_Net_Sales,

    ROUND(
        SUM(oi.Quantity * p.UnitCost),
        2
    ) AS Total_Cost,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
            - oi.Quantity * p.UnitCost
        ),
        2
    ) AS Total_Profit

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID
JOIN products p
    ON oi.ProductID = p.ProductID

WHERE o.OrderStatus = 'Delivered';

-- 3.9 OVERALL BUSINESS PROFIT MARGIN ANALYSIS


SELECT
    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ),
        2
    ) AS Total_Net_Sales,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
            - oi.Quantity * p.UnitCost
        ),
        2
    ) AS Total_Profit,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
            - oi.Quantity * p.UnitCost
        ) * 100.0
        /
        NULLIF(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ),
            0
        ),
        2
    ) AS Profit_Margin_Percentage

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID
JOIN products p
    ON oi.ProductID = p.ProductID

WHERE o.OrderStatus = 'Delivered';
-- 3.10 DISCOUNT IMPACT ON NET SALES ANALYSIS

SELECT
    CASE
        WHEN COALESCE(oi.DiscountPct, 0) > 0
        THEN 'Discounted Sales'
        ELSE 'Non-Discounted Sales'
    END AS Sales_Type,

    COUNT(*) AS Total_Order_Items,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(oi.Quantity * oi.UnitPrice),
        2
    ) AS Gross_Sales,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            COALESCE(oi.DiscountPct, 0) / 100
        ),
        2
    ) AS Total_Discount,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ),
        2
    ) AS Net_Sales,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
            - oi.Quantity * p.UnitCost
        ),
        2
    ) AS Total_Profit

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID
JOIN products p
    ON oi.ProductID = p.ProductID

WHERE o.OrderStatus = 'Delivered'

GROUP BY Sales_Type
ORDER BY Net_Sales DESC;