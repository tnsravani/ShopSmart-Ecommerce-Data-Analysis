-- =========================================
-- STEP 6: CUSTOMER ANALYSIS
-- =========================================

-- 6.1 CUSTOMER PURCHASE SUMMARY

SELECT
    c.CustomerID,
    c.CustomerName,
    c.City,
    c.State,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue
FROM customers c
JOIN orders o
    ON c.CustomerID = o.CustomerID
JOIN order_items oi
    ON o.OrderID = oi.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY
    c.CustomerID,
    c.CustomerName,
    c.City,
    c.State
ORDER BY Total_Revenue DESC;
 -- 6.2 TOP 10 CUSTOMERS BY REVENUE

SELECT
    c.CustomerID,
    c.CustomerName,
    c.City,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue
FROM customers c
JOIN orders o
    ON c.CustomerID = o.CustomerID
JOIN order_items oi
    ON o.OrderID = oi.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY
    c.CustomerID,
    c.CustomerName,
    c.City
ORDER BY Total_Revenue DESC
LIMIT 10;
 -- 6.3 CUSTOMER ORDER FREQUENCY

SELECT
    CustomerID,
    CustomerName,
    Total_Orders,
    CASE
        WHEN Total_Orders = 1 THEN 'One-Time Customer'
        WHEN Total_Orders > 1 THEN 'Repeat Customer'
    END AS Customer_Type
FROM (
    SELECT
        c.CustomerID,
        c.CustomerName,
        COUNT(DISTINCT o.OrderID) AS Total_Orders
    FROM customers c
    JOIN orders o
        ON c.CustomerID = o.CustomerID
    WHERE o.OrderStatus = 'Delivered'
    GROUP BY c.CustomerID, c.CustomerName
) AS Customer_Summary
ORDER BY Total_Orders DESC;
 -- 6.4 CUSTOMER REVENUE CONTRIBUTION

SELECT
    c.CustomerID,
    c.CustomerName,

    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Customer_Revenue,

    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)) * 100 /
        NULLIF(
            (SELECT SUM(
                oi2.Quantity * oi2.UnitPrice *
                (1 - COALESCE(oi2.DiscountPct, 0) / 100)
            )
            FROM orders o2
            JOIN order_items oi2
                ON o2.OrderID = oi2.OrderID
            WHERE o2.OrderStatus = 'Delivered'),
            0
        ), 2
    ) AS Revenue_Contribution_Percentage

FROM customers c
JOIN orders o
    ON c.CustomerID = o.CustomerID
JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.CustomerID, c.CustomerName
ORDER BY Customer_Revenue DESC;
 -- 6.5 ONE-TIME CUSTOMERS ANALYSIS

SELECT
    c.CustomerID,
    c.CustomerName,
    c.City,
    c.State,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue
FROM customers c
JOIN orders o
    ON c.CustomerID = o.CustomerID
JOIN order_items oi
    ON o.OrderID = oi.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY
    c.CustomerID,
    c.CustomerName,
    c.City,
    c.State
HAVING COUNT(DISTINCT o.OrderID) = 1
ORDER BY Total_Revenue DESC;
-- 6.6 CUSTOMER-WISE AVERAGE ORDER VALUE

SELECT
    CustomerID,
    CustomerName,
    Total_Orders,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    ROUND(
        Total_Revenue / NULLIF(Total_Orders, 0), 2
    ) AS Average_Order_Value
FROM (
    SELECT
        c.CustomerID,
        c.CustomerName,
        COUNT(DISTINCT o.OrderID) AS Total_Orders,
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Total_Revenue
    FROM customers c
    JOIN orders o
        ON c.CustomerID = o.CustomerID
    JOIN order_items oi
        ON o.OrderID = oi.OrderID
    WHERE o.OrderStatus = 'Delivered'
    GROUP BY c.CustomerID, c.CustomerName
) AS Customer_Order_Summary
ORDER BY Average_Order_Value DESC;
-- 6.7 NEW VS REPEAT CUSTOMER REVENUE ANALYSIS
-- ==========================================

WITH Customer_Summary AS
(
    SELECT
        o.CustomerID,
        COUNT(DISTINCT o.OrderID) AS Total_Orders,

        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Net_Sales

    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY o.CustomerID
),

Customer_Segments AS
(
    SELECT
        CustomerID,
        Total_Orders,
        Net_Sales,

        CASE
            WHEN Total_Orders = 1 THEN 'One-Time Customer'
            ELSE 'Repeat Customer'
        END AS Customer_Type

    FROM Customer_Summary
)

SELECT
    Customer_Type,
    COUNT(*) AS Total_Customers,
    SUM(Total_Orders) AS Total_Orders,

    ROUND(SUM(Net_Sales), 2) AS Total_Net_Sales,

    ROUND(AVG(Net_Sales), 2) AS Average_Customer_Sales,

    ROUND(
        SUM(Net_Sales) * 100.0 /
        NULLIF((SELECT SUM(Net_Sales)
                FROM Customer_Segments), 0),
        2
    ) AS Revenue_Contribution_Percentage

FROM Customer_Segments

GROUP BY Customer_Type;
-- 6.8 CUSTOMER SEGMENTATION BY PURCHASE VALUE
-- ==========================================

WITH Customer_Sales AS
(
    SELECT
        o.CustomerID,

        COUNT(DISTINCT o.OrderID) AS Total_Orders,

        ROUND(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ), 2
        ) AS Net_Sales

    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY o.CustomerID
),

Customer_Averages AS
(
    SELECT
        *,
        AVG(Net_Sales) OVER () AS Average_Customer_Sales
    FROM Customer_Sales
)

SELECT
    CustomerID,
    Total_Orders,
    Net_Sales,

    CASE
        WHEN Net_Sales >= Average_Customer_Sales * 1.5
            THEN 'High Value Customer'

        WHEN Net_Sales >= Average_Customer_Sales * 0.75
            THEN 'Medium Value Customer'

        ELSE 'Low Value Customer'
    END AS Customer_Segment

FROM Customer_Averages

ORDER BY Net_Sales DESC;
-- 6.9 TOP CUSTOMERS BY ORDER FREQUENCY
-- ==========================================

SELECT
    o.CustomerID,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Net_Sales,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) / NULLIF(COUNT(DISTINCT o.OrderID), 0),
        2
    ) AS Average_Order_Value

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY o.CustomerID

ORDER BY Total_Orders DESC, Net_Sales DESC

LIMIT 10;
