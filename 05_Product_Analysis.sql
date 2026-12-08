-- =========================================
--  PRODUCT ANALYSIS
-- =========================================

-- 5.1 PRODUCT-WISE SALES PERFORMANCE

SELECT
    p.ProductID,
    p.ProductName,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity_Sold,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue
FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY p.ProductID, p.ProductName
ORDER BY Total_Revenue DESC;
-- 5.2 TOP 5 PRODUCTS BY REVENUE

SELECT
    p.ProductID,
    p.ProductName,
    SUM(oi.Quantity) AS Total_Quantity_Sold,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue
FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY p.ProductID, p.ProductName
ORDER BY Total_Revenue DESC
LIMIT 5;
-- 5.3 BOTTOM 5 PRODUCTS BY REVENUE

SELECT
    p.ProductID,
    p.ProductName,
    SUM(oi.Quantity) AS Total_Quantity_Sold,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue
FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY p.ProductID, p.ProductName
ORDER BY Total_Revenue ASC
LIMIT 5;
 -- 5.4 PRODUCT REVENUE CONTRIBUTION

SELECT
    p.ProductName,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Product_Revenue,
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
FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY p.ProductID, p.ProductName
ORDER BY Product_Revenue DESC;
 -- 5.5 PRODUCT QUANTITY VS REVENUE ANALYSIS

SELECT
    p.ProductName,
    SUM(oi.Quantity) AS Total_Quantity_Sold,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)), 2
    ) AS Total_Revenue,
    ROUND(
        SUM(oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100))
        / NULLIF(SUM(oi.Quantity), 0), 2
    ) AS Revenue_Per_Unit
FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID
WHERE o.OrderStatus = 'Delivered'
GROUP BY p.ProductID, p.ProductName
ORDER BY Total_Revenue DESC;
 -- 5.6 CATEGORY-WISE SALES ANALYSIS

SELECT
    p.Category,
    COUNT(DISTINCT p.ProductID) AS Products_Sold,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(oi.Quantity) AS Total_Quantity_Sold,

    ROUND(SUM(oi.Quantity * oi.UnitPrice), 2) AS Gross_Sales,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        COALESCE(oi.DiscountPct, 0) / 100
    ), 2) AS Total_Discount,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)
    ), 2) AS Net_Sales

FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY p.Category
ORDER BY Net_Sales DESC;
 -- 5.7 PRODUCT-WISE PROFITABILITY ANALYSIS

SELECT
    p.ProductID,
    p.ProductName,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice
    ), 2) AS Gross_Sales,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        COALESCE(oi.DiscountPct, 0) / 100
    ), 2) AS Total_Discount,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)
    ), 2) AS Net_Sales,

    ROUND(SUM(
        oi.Quantity * p.UnitCost
    ), 2) AS Total_Cost,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)
        - oi.Quantity * p.UnitCost
    ), 2) AS Profit,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
            - oi.Quantity * p.UnitCost
        ) * 100 /
        NULLIF(SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 0), 2
    ) AS Profit_Margin_Percentage

FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY p.ProductID, p.ProductName
ORDER BY Profit DESC;
 -- 5.8 CATEGORY-WISE PROFITABILITY ANALYSIS

SELECT
    p.Category,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)
    ), 2) AS Net_Sales,

    ROUND(SUM(
        oi.Quantity * p.UnitCost
    ), 2) AS Total_Cost,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)
        - oi.Quantity * p.UnitCost
    ), 2) AS Total_Profit,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
            - oi.Quantity * p.UnitCost
        ) * 100 /
        NULLIF(SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 0), 2
    ) AS Profit_Margin_Percentage

FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY p.Category
ORDER BY Total_Profit DESC;
 -- 5.9 PRODUCTS NEVER ORDERED

SELECT
    p.ProductID,
    p.ProductName,
    p.Category,
    p.SubCategory,
    p.SellingPrice

FROM products p

WHERE NOT EXISTS (
    SELECT 1
    FROM order_items oi
    WHERE oi.ProductID = p.ProductID
)
ORDER BY p.ProductName;
-- 5.10 PRODUCT RANKING WITHIN CATEGORY

WITH Product_Category_Sales AS (
    SELECT
        p.Category,
        p.ProductID,
        p.ProductName,

        ROUND(SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2) AS Product_Revenue

    FROM products p
    JOIN order_items oi
        ON p.ProductID = oi.ProductID
    JOIN orders o
        ON oi.OrderID = o.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY
        p.Category,
        p.ProductID,
        p.ProductName
),

Ranked_Products AS (
    SELECT
        Category,
        ProductID,
        ProductName,
        Product_Revenue,

        DENSE_RANK() OVER (
            PARTITION BY Category
            ORDER BY Product_Revenue DESC
        ) AS Product_Rank

    FROM Product_Category_Sales
)

SELECT *
FROM Ranked_Products
ORDER BY Category, Product_Rank;
 -- 5.11 FREQUENTLY SOLD BUT LOW-REVENUE PRODUCTS

WITH Product_Performance AS (
    SELECT
        p.ProductID,
        p.ProductName,

        COUNT(DISTINCT o.OrderID) AS Total_Orders,

        SUM(oi.Quantity) AS Total_Quantity,

        ROUND(
            SUM(
                oi.Quantity * oi.UnitPrice *
                (1 - COALESCE(oi.DiscountPct, 0) / 100)
            ), 2
        ) AS Total_Revenue

    FROM products p
    JOIN order_items oi
        ON p.ProductID = oi.ProductID
    JOIN orders o
        ON oi.OrderID = o.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY p.ProductID, p.ProductName
),

Product_Ranks AS (
    SELECT
        *,

        DENSE_RANK() OVER (
            ORDER BY Total_Orders DESC
        ) AS Frequency_Rank,

        DENSE_RANK() OVER (
            ORDER BY Total_Revenue ASC
        ) AS Revenue_Rank

    FROM Product_Performance
)

SELECT
    ProductID,
    ProductName,
    Total_Orders,
    Total_Quantity,
    Total_Revenue,
    Frequency_Rank,
    Revenue_Rank

FROM Product_Ranks

WHERE Frequency_Rank <= 5
  AND Revenue_Rank <= 5

ORDER BY Frequency_Rank, Revenue_Rank;
 -- 5.12 HIGHEST-SELLING CATEGORY

SELECT
    p.Category,

    SUM(oi.Quantity) AS Total_Quantity,

    ROUND(SUM(
        oi.Quantity * oi.UnitPrice *
        (1 - COALESCE(oi.DiscountPct, 0) / 100)
    ), 2) AS Total_Net_Sales

FROM products p
JOIN order_items oi
    ON p.ProductID = oi.ProductID
JOIN orders o
    ON oi.OrderID = o.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY p.Category
ORDER BY Total_Net_Sales DESC
LIMIT 1;
-- 5.13 PRODUCT-WISE PROFIT MARGIN ANALYSIS
-- ==========================================

SELECT
    p.ProductID,
    p.ProductName,
    p.Category,

    SUM(oi.Quantity) AS Total_Quantity_Sold,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ), 2
    ) AS Net_Sales,

    ROUND(
        SUM(oi.Quantity * p.UnitCost), 2
    ) AS Total_Cost,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
            - oi.Quantity * p.UnitCost
        ), 2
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
            ), 0
        ), 2
    ) AS Profit_Margin_Percentage

FROM products p

JOIN order_items oi
    ON p.ProductID = oi.ProductID

JOIN orders o
    ON oi.OrderID = o.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category

ORDER BY Profit_Margin_Percentage DESC;
-- 5.14 PRODUCT DISCOUNT DEPENDENCY ANALYSIS
-- ==========================================

SELECT
    p.ProductID,
    p.ProductName,
    p.Category,

    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    SUM(oi.Quantity) AS Total_Quantity_Sold,

    SUM(
        CASE
            WHEN COALESCE(oi.DiscountPct, 0) > 0
            THEN oi.Quantity
            ELSE 0
        END
    ) AS Discounted_Quantity,

    ROUND(
        SUM(
            CASE
                WHEN COALESCE(oi.DiscountPct, 0) > 0
                THEN oi.Quantity
                ELSE 0
            END
        ) * 100.0
        /
        NULLIF(SUM(oi.Quantity), 0),
        2
    ) AS Discount_Dependency_Percentage,

    ROUND(
        SUM(
            oi.Quantity * oi.UnitPrice *
            COALESCE(oi.DiscountPct, 0) / 100
        ), 2
    ) AS Total_Discount_Amount,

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

FROM products p

JOIN order_items oi
    ON p.ProductID = oi.ProductID

JOIN orders o
    ON oi.OrderID = o.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category

ORDER BY Discount_Dependency_Percentage DESC,
         Net_Sales DESC;
         -- 5.15 combination product analysis
         USE shopsmart;

WITH Order_Product_Summary AS (
    SELECT
        oi.OrderID,
        oi.ProductID,
        SUM(oi.Quantity) AS Total_Quantity

    FROM order_items oi
    JOIN orders o
        ON oi.OrderID = o.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY
        oi.OrderID,
        oi.ProductID
)

SELECT
    p1.ProductName AS Product_1,
    p2.ProductName AS Product_2,

    COUNT(DISTINCT op1.OrderID) AS Combination_Orders,

    SUM(op1.Total_Quantity) AS Product_1_Quantity,

    SUM(op2.Total_Quantity) AS Product_2_Quantity

FROM Order_Product_Summary op1

JOIN Order_Product_Summary op2
    ON op1.OrderID = op2.OrderID
    AND op1.ProductID < op2.ProductID

JOIN products p1
    ON op1.ProductID = p1.ProductID

JOIN products p2
    ON op2.ProductID = p2.ProductID

GROUP BY
    p1.ProductID,
    p1.ProductName,
    p2.ProductID,
    p2.ProductName

ORDER BY Combination_Orders DESC

LIMIT 10;
-- 5.16 abc clasification
WITH Product_Revenue AS (
    SELECT
        p.ProductID,
        p.ProductName,
        SUM(
            oi.Quantity * oi.UnitPrice *
            (1 - COALESCE(oi.DiscountPct, 0) / 100)
        ) AS Net_Revenue
    FROM products p
    JOIN order_items oi
        ON p.ProductID = oi.ProductID
    JOIN orders o
        ON oi.OrderID = o.OrderID
    WHERE o.OrderStatus = 'Delivered'
    GROUP BY p.ProductID, p.ProductName
),

Revenue_Percentage AS (
    SELECT
        *,
        Net_Revenue / SUM(Net_Revenue) OVER () * 100
            AS Revenue_Contribution
    FROM Product_Revenue
),

Cumulative_Revenue AS (
    SELECT
        *,
        SUM(Revenue_Contribution) OVER (
            ORDER BY Net_Revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS Cumulative_Contribution
    FROM Revenue_Percentage
)

SELECT
    ProductID,
    ProductName,
    ROUND(Net_Revenue, 2) AS Delivered_Revenue,
    ROUND(Revenue_Contribution, 2) AS Revenue_Contribution_Percentage,
    ROUND(Cumulative_Contribution, 2) AS Cumulative_Revenue_Percentage,

    CASE
        WHEN Cumulative_Contribution <= 80 THEN 'A'
        WHEN Cumulative_Contribution <= 95 THEN 'B'
        ELSE 'C'
    END AS ABC_Category

FROM Cumulative_Revenue
ORDER BY Net_Revenue DESC;


