-- =========================================
-- STEP 7: CUSTOMER RETENTION ANALYSIS
-- =========================================

-- 7.1 CUSTOMER REPEAT PURCHASE RATE
WITH Customer_Order_Count AS (
    SELECT
        c.CustomerID,
        c.CustomerName,
        COUNT(DISTINCT o.OrderID) AS Total_Orders
    FROM customers c
    JOIN orders o
        ON c.CustomerID = o.CustomerID
    WHERE o.OrderStatus = 'Delivered'
    GROUP BY
        c.CustomerID,
        c.CustomerName
)

SELECT
    COUNT(*) AS Total_Purchasing_Customers,

    SUM(
        CASE
            WHEN Total_Orders > 1 THEN 1
            ELSE 0
        END
    ) AS Repeat_Customers,

    SUM(
        CASE
            WHEN Total_Orders = 1 THEN 1
            ELSE 0
        END
    ) AS One_Time_Customers,

    ROUND(
        SUM(
            CASE WHEN Total_Orders > 1 THEN 1 ELSE 0 END
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS Repeat_Purchase_Rate_Percentage,

    ROUND(
        SUM(
            CASE WHEN Total_Orders = 1 THEN 1 ELSE 0 END
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS One_Time_Customer_Percentage

FROM Customer_Order_Count;
 -- 7.2 CUSTOMER RETENTION SUMMARY

SELECT
    c.CustomerID,
    c.CustomerName,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    MIN(o.OrderDate) AS First_Purchase_Date,

    MAX(o.OrderDate) AS Last_Purchase_Date,

    DATEDIFF(
        (SELECT MAX(OrderDate)
         FROM orders
         WHERE OrderStatus = 'Delivered'),
        MAX(o.OrderDate)
    ) AS Days_Since_Last_Purchase,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Historical_Revenue

FROM customers c
JOIN orders o
    ON c.CustomerID = o.CustomerID
JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.CustomerID, c.CustomerName
ORDER BY Days_Since_Last_Purchase DESC;
 -- 7.3 DAYS BETWEEN CUSTOMER PURCHASES

WITH Customer_Order_Dates AS (
    SELECT
        CustomerID,
        OrderID,
        OrderDate,

        LAG(OrderDate) OVER (
            PARTITION BY CustomerID
            ORDER BY OrderDate, OrderID
        ) AS Previous_Order_Date

    FROM orders
    WHERE OrderStatus = 'Delivered'
)

SELECT
    CustomerID,
    OrderID,
    Previous_Order_Date,
    OrderDate AS Current_Order_Date,

    DATEDIFF(
        OrderDate,
        Previous_Order_Date
    ) AS Days_Between_Purchases

FROM Customer_Order_Dates
WHERE Previous_Order_Date IS NOT NULL
ORDER BY CustomerID, Current_Order_Date;
-- 7.4 RFM CUSTOMER SEGMENTATION

WITH Customer_RFM AS (
    SELECT
        c.CustomerID,
        c.CustomerName,

        DATEDIFF(
            (SELECT MAX(OrderDate)
             FROM orders
             WHERE OrderStatus = 'Delivered'),
            MAX(o.OrderDate)
        ) AS Recency_Days,

        COUNT(DISTINCT o.OrderID) AS Frequency,

        ROUND(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ), 2
        ) AS Monetary

    FROM customers c
    JOIN orders o
        ON c.CustomerID = o.CustomerID
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY c.CustomerID, c.CustomerName
),

RFM_Scores AS (
    SELECT
        *,
        NTILE(4) OVER (
            ORDER BY Recency_Days DESC
        ) AS R_Score,

        NTILE(4) OVER (
            ORDER BY Frequency ASC
        ) AS F_Score,

        NTILE(4) OVER (
            ORDER BY Monetary ASC
        ) AS M_Score

    FROM Customer_RFM
)

SELECT
    CustomerID,
    CustomerName,
    Recency_Days,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,

    (R_Score + F_Score + M_Score) AS RFM_Total_Score,

    CASE
        WHEN R_Score >= 3
         AND F_Score >= 3
         AND M_Score >= 3
            THEN 'Champions'

        WHEN R_Score >= 2
         AND F_Score >= 3
            THEN 'Loyal Customers'

        WHEN R_Score = 1
         AND F_Score >= 2
            THEN 'At Risk'

        ELSE 'Regular Customers'
    END AS Customer_Segment

FROM RFM_Scores
ORDER BY RFM_Total_Score DESC;
-- 7.6 CUSTOMER COHORT RETENTION ANALYSIS

WITH Customer_First_Purchase AS (
    SELECT
        CustomerID,
        MIN(OrderDate) AS First_Purchase_Date

    FROM orders

    WHERE OrderStatus = 'Delivered'

    GROUP BY CustomerID
),

Customer_Cohort AS (
    SELECT
        CustomerID,

        DATE_FORMAT(
            First_Purchase_Date, '%Y-%m'
        ) AS Cohort_Month

    FROM Customer_First_Purchase
),

Customer_Activity AS (
    SELECT DISTINCT
        o.CustomerID,
        cc.Cohort_Month,

        DATE_FORMAT(
            o.OrderDate, '%Y-%m'
        ) AS Activity_Month,

        TIMESTAMPDIFF(
            MONTH,
            STR_TO_DATE(
                CONCAT(cc.Cohort_Month, '-01'),
                '%Y-%m-%d'
            ),
            STR_TO_DATE(
                DATE_FORMAT(o.OrderDate, '%Y-%m-01'),
                '%Y-%m-%d'
            )
        ) AS Cohort_Index

    FROM orders o

    JOIN Customer_Cohort cc
        ON o.CustomerID = cc.CustomerID

    WHERE o.OrderStatus = 'Delivered'
),

Cohort_Retention AS (
    SELECT
        Cohort_Month,
        Cohort_Index,

        COUNT(DISTINCT CustomerID) AS Retained_Customers

    FROM Customer_Activity

    GROUP BY
        Cohort_Month,
        Cohort_Index
),

Cohort_Size AS (
    SELECT
        Cohort_Month,

        MAX(
            CASE
                WHEN Cohort_Index = 0
                THEN Retained_Customers
            END
        ) AS Initial_Cohort_Customers

    FROM Cohort_Retention

    GROUP BY Cohort_Month
)

SELECT
    cr.Cohort_Month,
    cr.Cohort_Index,

    cr.Retained_Customers,

    cs.Initial_Cohort_Customers,

    ROUND(
        cr.Retained_Customers * 100.0 /
        NULLIF(cs.Initial_Cohort_Customers, 0),
        2
    ) AS Retention_Percentage

FROM Cohort_Retention cr

JOIN Cohort_Size cs
    ON cr.Cohort_Month = cs.Cohort_Month

ORDER BY
    cr.Cohort_Month,
    cr.Cohort_Index;
-- 7.5 AT-RISK CUSTOMER IDENTIFICATION

WITH Customer_Last_Purchase AS (
    SELECT
        c.CustomerID,
        c.CustomerName,
        MAX(o.OrderDate) AS Last_Purchase_Date,
        COUNT(DISTINCT o.OrderID) AS Total_Orders,

        ROUND(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ), 2
        ) AS Historical_Revenue

    FROM customers c
    JOIN orders o
        ON c.CustomerID = o.CustomerID
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY c.CustomerID, c.CustomerName
)

SELECT
    CustomerID,
    CustomerName,
    Last_Purchase_Date,
    Total_Orders,
    Historical_Revenue,

    DATEDIFF(
        (SELECT MAX(OrderDate)
         FROM orders
         WHERE OrderStatus = 'Delivered'),
        Last_Purchase_Date
    ) AS Days_Since_Last_Purchase,

    CASE
        WHEN DATEDIFF(
            (SELECT MAX(OrderDate)
             FROM orders
             WHERE OrderStatus = 'Delivered'),
            Last_Purchase_Date
        ) > 90
        THEN 'At Risk'
        ELSE 'Recently Active'
    END AS Retention_Status

FROM Customer_Last_Purchase

ORDER BY Days_Since_Last_Purchase DESC;
-- 7.7 HISTORICAL CUSTOMER LIFETIME VALUE

SELECT
    c.CustomerID,
    c.CustomerName,

    MIN(o.OrderDate) AS First_Order_Date,
    MAX(o.OrderDate) AS Last_Order_Date,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Historical_Customer_Value,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) / NULLIF(COUNT(DISTINCT o.OrderID), 0),
        2
    ) AS Average_Order_Value

FROM customers c
JOIN orders o
    ON c.CustomerID = o.CustomerID
JOIN order_items oi
    ON o.OrderID = oi.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.CustomerID, c.CustomerName

ORDER BY Historical_Customer_Value DESC;
-- ==========================================
-- 7.8 CUSTOMER RETENTION VS REVENUE
--     CONTRIBUTION ANALYSIS
-- ==========================================

WITH Customer_Summary AS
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

Retention_Groups AS
(
    SELECT
        CustomerID,
        Total_Orders,
        Net_Sales,

        CASE
            WHEN Total_Orders >= 2
                THEN 'Retained Customer'
            ELSE 'One-Time Customer'
        END AS Retention_Status

    FROM Customer_Summary
)

SELECT
    Retention_Status,

    COUNT(*) AS Total_Customers,

    SUM(Total_Orders) AS Total_Orders,

    ROUND(SUM(Net_Sales), 2) AS Total_Net_Sales,

    ROUND(AVG(Net_Sales), 2) AS Average_Customer_Revenue,

    ROUND(
        SUM(Net_Sales) * 100.0 /
        NULLIF(
            (SELECT SUM(Net_Sales) FROM Retention_Groups),
            0
        ),
        2
    ) AS Revenue_Contribution_Percentage

FROM Retention_Groups

GROUP BY Retention_Status;