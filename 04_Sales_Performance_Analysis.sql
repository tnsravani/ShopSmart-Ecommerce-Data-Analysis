
--  SALES PERFORMANCE ANALYSIS
 -- 4.1 MONTHLY SALES PERFORMANCE

SELECT
    DATE_FORMAT(o.OrderDate, '%Y-%m') AS Sales_Month,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Net_Revenue

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY DATE_FORMAT(o.OrderDate, '%Y-%m')

ORDER BY Sales_Month;
-- 4.2 MONTH-OVER-MONTH REVENUE GROWTH

WITH Monthly_Sales AS (
    SELECT
        DATE_FORMAT(o.OrderDate, '%Y-%m') AS Sales_Month,
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Monthly_Revenue
    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID
    WHERE o.OrderStatus = 'Delivered'
    GROUP BY DATE_FORMAT(o.OrderDate, '%Y-%m')
),
Sales_With_Previous AS (
    SELECT
        Sales_Month,
        Monthly_Revenue,
        LAG(Monthly_Revenue) OVER (
            ORDER BY Sales_Month
        ) AS Previous_Month_Revenue
    FROM Monthly_Sales
)
SELECT
    Sales_Month,
    ROUND(Monthly_Revenue, 2) AS Current_Month_Revenue,
    ROUND(Previous_Month_Revenue, 2) AS Previous_Month_Revenue,
    ROUND(
        (Monthly_Revenue - Previous_Month_Revenue)
        * 100 / NULLIF(Previous_Month_Revenue, 0), 2
    ) AS MoM_Growth_Percentage
FROM Sales_With_Previous
ORDER BY Sales_Month;
-- 4.3 QUARTERLY SALES PERFORMANCE

SELECT
    YEAR(o.OrderDate) AS Sales_Year,
    QUARTER(o.OrderDate) AS Sales_Quarter,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Quarterly_Revenue
FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY
    YEAR(o.OrderDate),
    QUARTER(o.OrderDate)
ORDER BY
    Sales_Year,
    Sales_Quarter;
   -- 4.4 DAY-WISE SALES PERFORMANCE

SELECT
    DAYNAME(o.OrderDate) AS Sales_Day,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue
FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY
    DAYOFWEEK(o.OrderDate),
    DAYNAME(o.OrderDate)
ORDER BY
    DAYOFWEEK(o.OrderDate);
 -- 4.5 ORDER VALUE ANALYSIS

SELECT
    o.OrderID,
    o.OrderDate,
    o.CustomerID,
    COUNT(DISTINCT oi.ProductID) AS Unique_Products,
    SUM(oi.Quantity) AS Total_Quantity,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Order_Value
FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY
    o.OrderID,
    o.OrderDate,
    o.CustomerID
ORDER BY Order_Value DESC;
-- 4.6 DELIVERED SALES BY PAYMENT METHOD

SELECT
    o.PaymentMethod,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue,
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
FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY o.PaymentMethod
ORDER BY Total_Revenue DESC;
-- 4.7 AVERAGE DAILY SALES ANALYSIS
-- ==========================================

WITH Daily_Sales AS
(
    SELECT
        DATE(o.OrderDate) AS Sales_Date,

        COUNT(DISTINCT o.OrderID) AS Total_Orders,

        ROUND(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ), 2
        ) AS Daily_Net_Sales

    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY DATE(o.OrderDate)
)

SELECT
    Sales_Date,
    Total_Orders,
    Daily_Net_Sales,

    ROUND(
        AVG(Daily_Net_Sales) OVER (), 2
    ) AS Average_Daily_Sales

FROM Daily_Sales

ORDER BY Sales_Date;

-- 4.8 MONTHLY ORDER VOLUME TREND
-- ==========================================

SELECT
    DATE_FORMAT(OrderDate, '%Y-%m') AS Order_Month,

    COUNT(*) AS Total_Orders,

    SUM(
        CASE
            WHEN OrderStatus = 'Delivered' THEN 1
            ELSE 0
        END
    ) AS Delivered_Orders,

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

FROM orders

GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')

ORDER BY Order_Month;
-- ==========================================
-- 4.9 DISCOUNT-WISE SALES PERFORMANCE ANALYSIS
-- ==========================================

SELECT
    CASE
        WHEN COALESCE(oi.DiscountPct, 0) = 0
            THEN 'No Discount'

        WHEN oi.DiscountPct <= 10
            THEN '1% - 10% Discount'

        WHEN oi.DiscountPct <= 20
            THEN '11% - 20% Discount'

        ELSE 'Above 20% Discount'
    END AS Discount_Category,

    COUNT(*) AS Total_Order_Items,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(oi.Quantity * oi.UnitPrice), 2
    ) AS Gross_Sales,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            COALESCE(oi.DiscountPct, 0) / 100
        ), 2
    ) AS Total_Discount,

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
            - oi.Quantity * p.UnitCost
        ), 2
    ) AS Total_Profit

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID
JOIN products p
    ON oi.ProductID = p.ProductID

WHERE o.OrderStatus = 'Delivered'

GROUP BY Discount_Category

ORDER BY Net_Sales DESC;