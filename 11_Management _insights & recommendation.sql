-- 9.1 Overall Business Performance

WITH Order_KPIs AS (
    SELECT
        COUNT(DISTINCT OrderID) AS Total_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'delivered'
            THEN OrderID
        END) AS Delivered_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
            THEN OrderID
        END) AS Cancelled_Orders

    FROM orders
),

Sales_KPIs AS (
    SELECT
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Total_Net_Sales,

        SUM(
            CASE
                WHEN LOWER(TRIM(o.OrderStatus)) = 'delivered'
                THEN oi.Quantity * oi.UnitPrice *
                     (1 - COALESCE(oi.DiscountPct, 0) / 100)
                ELSE 0
            END
        ) AS Delivered_Net_Sales

    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID
)

SELECT
    ok.Total_Orders,
    ok.Delivered_Orders,
    ok.Cancelled_Orders,

    ROUND(
        ok.Cancelled_Orders * 100.0 /
        NULLIF(ok.Total_Orders, 0), 2
    ) AS Cancellation_Rate,

    ROUND(sk.Total_Net_Sales, 2) AS Total_Net_Sales,

    ROUND(sk.Delivered_Net_Sales, 2)
        AS Delivered_Net_Sales

FROM Order_KPIs ok
CROSS JOIN Sales_KPIs sk;
-- 9.2 Revenue Concentration Analysis

WITH Product_Revenue AS (
    SELECT
        oi.ProductID,

        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Net_Revenue

    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE LOWER(TRIM(o.OrderStatus)) = 'delivered'

    GROUP BY oi.ProductID
),

Total_Revenue AS (
    SELECT SUM(Net_Revenue) AS Overall_Revenue
    FROM Product_Revenue
)

SELECT
    pr.ProductID,
    ROUND(pr.Net_Revenue, 2) AS Product_Revenue,

    ROUND(
        pr.Net_Revenue * 100.0 /
        NULLIF(tr.Overall_Revenue, 0), 2
    ) AS Revenue_Contribution_Percentage,

    DENSE_RANK() OVER (
        ORDER BY pr.Net_Revenue DESC
    ) AS Revenue_Rank

FROM Product_Revenue pr
CROSS JOIN Total_Revenue tr

ORDER BY Product_Revenue DESC;
-- 9.3 Customer Retention & Revenue Contribution

WITH Customer_Sales AS (
    SELECT
        o.CustomerID,

        COUNT(DISTINCT o.OrderID) AS Total_Orders,

        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Customer_Revenue

    FROM orders o
    JOIN order_items oi
        ON o.OrderID = oi.OrderID

    WHERE LOWER(TRIM(o.OrderStatus)) = 'delivered'

    GROUP BY o.CustomerID
),

Customer_Type AS (
    SELECT
        CustomerID,
        Total_Orders,
        Customer_Revenue,

        CASE
            WHEN Total_Orders = 1
                THEN 'One-Time Customer'
            ELSE 'Repeat Customer'
        END AS Customer_Segment

    FROM Customer_Sales
)

SELECT
    Customer_Segment,

    COUNT(*) AS Number_Of_Customers,

    SUM(Total_Orders) AS Total_Orders,

    ROUND(SUM(Customer_Revenue), 2) AS Total_Revenue,

    ROUND(AVG(Customer_Revenue), 2) AS Average_Revenue

FROM Customer_Type

GROUP BY Customer_Segment;
-- 9.4 Low Performing Products Analysis

WITH Product_Performance AS (
    SELECT
        p.ProductID,
        p.Category,

        COALESCE(SUM(
            CASE
                WHEN LOWER(TRIM(o.OrderStatus)) = 'delivered'
                THEN oi.Quantity
                ELSE 0
            END
        ), 0) AS Total_Quantity_Sold,

        COALESCE(SUM(
            CASE
                WHEN LOWER(TRIM(o.OrderStatus)) = 'delivered'
                THEN oi.Quantity * oi.UnitPrice *
                     (1 - COALESCE(oi.DiscountPct, 0) / 100)
                ELSE 0
            END
        ), 0) AS Net_Revenue

    FROM products p

    LEFT JOIN order_items oi
        ON p.ProductID = oi.ProductID

    LEFT JOIN orders o
        ON oi.OrderID = o.OrderID

    GROUP BY p.ProductID, p.Category
)

SELECT
    ProductID,
    Category,
    Total_Quantity_Sold,
    ROUND(Net_Revenue, 2) AS Net_Revenue,

    CASE
        WHEN Total_Quantity_Sold = 0
            THEN 'No Delivered Sales'
        WHEN Net_Revenue < (
            SELECT AVG(Net_Revenue)
            FROM Product_Performance
        )
            THEN 'Below Average Revenue'
        ELSE 'Performing Above Average'
    END AS Product_Performance_Status

FROM Product_Performance

ORDER BY Net_Revenue ASC;
-- 9.5 Sales & Cancellation Risk Analysis

WITH Payment_Analysis AS (
    SELECT
        PaymentMethod,

        COUNT(DISTINCT OrderID) AS Total_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'delivered'
            THEN OrderID
        END) AS Delivered_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
            THEN OrderID
        END) AS Cancelled_Orders

    FROM orders
    GROUP BY PaymentMethod
)

SELECT
    PaymentMethod,
    Total_Orders,
    Delivered_Orders,
    Cancelled_Orders,

    ROUND(
        Cancelled_Orders * 100.0 /
        NULLIF(Total_Orders, 0), 2
    ) AS Cancellation_Rate,

    CASE
        WHEN Cancelled_Orders * 100.0 /
             NULLIF(Total_Orders, 0) >= 20
            THEN 'High Cancellation Risk'
        WHEN Cancelled_Orders * 100.0 /
             NULLIF(Total_Orders, 0) >= 10
            THEN 'Medium Cancellation Risk'
        ELSE 'Low Cancellation Risk'
    END AS Risk_Category

FROM Payment_Analysis

ORDER BY Cancellation_Rate DESC;
-- 9.6 Management Recommendations

WITH Business_Metrics AS (
    SELECT
        COUNT(DISTINCT OrderID) AS Total_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'cancelled'
            THEN OrderID
        END) AS Cancelled_Orders,

        COUNT(DISTINCT CASE
            WHEN LOWER(TRIM(OrderStatus)) = 'delivered'
            THEN OrderID
        END) AS Delivered_Orders

    FROM orders
),

Customer_Metrics AS (
    SELECT
        COUNT(*) AS Total_purchasing_Customers,

        SUM(
            CASE
                WHEN Order_Count > 1 THEN 1
                ELSE 0
            END
        ) AS Repeat_Customers

    FROM (
        SELECT
            CustomerID,
            COUNT(DISTINCT OrderID) AS Order_Count

        FROM orders

        WHERE LOWER(TRIM(OrderStatus)) = 'delivered'

        GROUP BY CustomerID
    ) customer_orders
)

SELECT
    'Cancellation Management' AS Business_Area,

    CASE
        WHEN bm.Cancelled_Orders * 100.0 /
             NULLIF(bm.Total_Orders, 0) >= 20
        THEN 'Investigate cancellation reasons and improve order confirmation process'
        ELSE 'Continue monitoring cancellation rate'
    END AS Recommendation

FROM Business_Metrics bm

UNION ALL

SELECT
    'Customer Retention',

    CASE
        WHEN cm.Repeat_Customers * 100.0 /
             NULLIF(cm.Total_purchasing_Customers, 0) < 50
        THEN 'Introduce loyalty programs and repeat purchase campaigns'
        ELSE 'Strengthen customer loyalty and retention programs'
    END

FROM Customer_Metrics cm

UNION ALL

SELECT
    'Sales Growth',

    'Focus on high-performing products and evaluate opportunities to improve low-performing products'

;