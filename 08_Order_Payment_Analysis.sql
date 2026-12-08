-- 8.1 Payment Method-wise Cancellation Analysis

SELECT
    PaymentMethod,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    COUNT(DISTINCT CASE
        WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
        THEN OrderID
    END) AS Cancelled_Orders,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
            THEN OrderID
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT OrderID), 0),
        2
    ) AS Cancellation_Rate_Percentage

FROM orders

GROUP BY PaymentMethod

ORDER BY Cancellation_Rate_Percentage DESC;
 #8.2 Order Status Distribution by Payment Method

SELECT
    PaymentMethod,
    COUNT(DISTINCT OrderID) AS Total_Orders,

    COUNT(DISTINCT CASE
        WHEN LOWER(TRIM(OrderStatus)) = 'delivered'
        THEN OrderID
    END) AS Delivered_Orders,

    COUNT(DISTINCT CASE
        WHEN LOWER(TRIM(OrderStatus)) = 'shipped'
        THEN OrderID
    END) AS Shipped_Orders,

    COUNT(DISTINCT CASE
        WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
        THEN OrderID
    END) AS Cancelled_Orders

FROM orders
GROUP BY PaymentMethod
ORDER BY Total_Orders DESC;
 -- 8.3 Monthly Order Cancellation Trend

SELECT
    DATE_FORMAT(OrderDate, '%Y-%m') AS Order_Month,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    COUNT(DISTINCT CASE
        WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
        THEN OrderID
    END) AS Cancelled_Orders,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
            THEN OrderID
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT OrderID), 0),
        2
    ) AS Cancellation_Rate_Percentage

FROM orders
GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')
ORDER BY Order_Month;
 -- 8.4 Cancelled Order Value by Payment Method

SELECT
    o.PaymentMethod,

    COUNT(DISTINCT o.OrderID) AS Cancelled_Orders,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Cancelled_Order_Value

FROM orders o

JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE LOWER(TRIM(o.OrderStatus)) = 'cancelled'

GROUP BY o.PaymentMethod

ORDER BY Cancelled_Order_Value DESC;
 -- 8.5 Payment Method Performance Ranking

WITH Payment_Sales AS (
    SELECT
        o.PaymentMethod,

        COUNT(DISTINCT o.OrderID) AS Delivered_Orders,

        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Net_Sales

    FROM orders o

    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE LOWER(TRIM(o.OrderStatus)) = 'delivered'

    GROUP BY o.PaymentMethod
)

SELECT
    PaymentMethod,
    Delivered_Orders,
    ROUND(Net_Sales, 2) AS Net_Sales,

    DENSE_RANK() OVER (
        ORDER BY Net_Sales DESC
    ) AS Sales_Rank

FROM Payment_Sales
ORDER BY Sales_Rank;
-- 8.6 Management Summary of Order & Payment Risks

WITH Order_Summary AS (
    SELECT
        COUNT(DISTINCT OrderID) AS Total_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'delivered'
            THEN OrderID
        END) AS Delivered_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'shipped'
            THEN OrderID
        END) AS Shipped_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
            THEN OrderID
        END) AS Cancelled_Orders

    FROM orders
),

Delivered_Sales AS (
    SELECT
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Delivered_Net_Sales

    FROM orders o

    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE LOWER(TRIM(o.OrderStatus)) = 'delivered'
)

SELECT
    os.Total_Orders,
    os.Delivered_Orders,
    os.Shipped_Orders,
    os.Cancelled_Orders,

    ROUND(
        os.Cancelled_Orders * 100.0 /
        NULLIF(os.Total_Orders, 0),
        2
    ) AS Cancellation_Rate_Percentage,

    ROUND(
        ds.Delivered_Net_Sales, 2
    ) AS Delivered_Net_Sales

FROM Order_Summary os
CROSS JOIN Delivered_Sales ds;
SELECT
    o.OrderStatus,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Items,

    ROUND(
        SUM(oi.Quantity) /
        NULLIF(COUNT(DISTINCT o.OrderID), 0),
        2
    ) AS Average_Items_Per_Order

FROM orders o

JOIN order_items oi
    ON o.OrderID = oi.OrderID

GROUP BY o.OrderStatus

ORDER BY Average_Items_Per_Order DESC;
-- 8.8 ORDER STATUS-WISE REVENUE
--     AND ORDER VOLUME ANALYSIS
-- ==========================================

SELECT
    o.OrderStatus,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Order_Item_Value,

    ROUND(
        SUM(
            CASE
                WHEN o.OrderStatus = 'Delivered'
                THEN oi.Quantity * oi.UnitPrice *
                     (1 - COALESCE(oi.DiscountPct, 0) / 100)
                ELSE 0
            END
        ), 2
    ) AS Realized_Net_Sales

FROM orders o
JOIN order_items oi
    ON o.OrderID = oi.OrderID

GROUP BY o.OrderStatus

ORDER BY Total_Orders DESC;

-- 8.9 overall dicount revenue analysis

USE shopsmart;

SELECT
    SUM(oi.Quantity * oi.UnitPrice) AS Gross_Revenue,

    SUM(
        oi.Quantity * oi.UnitPrice
        * oi.DiscountPct / 100
    ) AS Total_Discount,

    SUM(
        oi.Quantity * oi.UnitPrice
        * (1 - oi.DiscountPct / 100)
    ) AS Net_Revenue,

    ROUND(
        SUM(oi.Quantity * oi.UnitPrice * oi.DiscountPct / 100)
        / NULLIF(SUM(oi.Quantity * oi.UnitPrice), 0) * 100,
        2
    ) AS Weighted_Discount_Rate

FROM order_items oi;