-- =====================================
-- SHOPSMART SQL ANALYSIS PROJECT
-- =====================================

-- 0. SHOPSMART DATABASE SETUP

-- 1. DATABASE VALIDATION

-- 2. DATA QUALITY CHECKS

		  -- 2.1 Check NULL and Empty Values in Customers Table
          -- 2.2 Check NULL and Empty Values in Products Table
          -- 2.3 Check NULL and Empty Values in Orders Table
          -- 2.4 Check NULL and Empty Values in Order_Items Table
          -- 2.5 Check Duplicate Customer IDs
          -- 2.6 Check Duplicate Product IDs
          -- 2.7 Check Duplicate Order IDs
          -- 2.8 Check Duplicate Order_Items Records
          -- 2.9 Check Order Status Values
          -- 2.10 Check Invalid Quantity and Unit Price
          -- 2.11 Check Invalid Discount Percentage
          -- 2.12 Check Invalid Customer ID References in Orders
          -- 2.13 Check Invalid Product ID References in Order_Items
          -- 2.14 Data Quality Summary – Final Record Counts 

-- 3.  BUSINESS KPIs ANALYSIS

		   -- 3.1 Overall Business Performance
           -- 3.2 Average Order Value (AOV) Analysis
           -- 3.3 Order Cancellation Rate Analysis
           -- 3.4 Order Status Revenue Analysis
           -- 3.5 Sales Performance by Payment Method
           -- 3.6 State-wise Sales Performance Analysis
           -- 3.7 City-wise Sales Performance Analysis
           -- 3.8 Overall Business Profit Analysis
		   -- 3.9 Overall Business Profit Margin Analysis
           -- 3.10 Discount Impact on Net Sales Analysis
           
-- 4. SALES PERFORMANCE ANALYSIS
           
            -- 4.1 Monthly Sales Performance
            -- 4.2 Month-over-Month (MoM) Revenue Growth
            -- 4.3 Quarterly Sales Performance
            -- 4.4 Day-wise Sales Performance
            -- 4.5 Order Value Analysis
            -- 4.6 Delivered Sales by Payment Method
            -- 4.7 Average Daily Sales Analysis
            -- 4.8 Monthly Order Volume Trend
            -- 4.9 Discount-wise Sales Performance Analysis
            
-- 5. PRODUCT PERFORMANCE ANALYSIS

			-- 5.1 Product-wise Sales Performance
			-- 5.2 Top 5 Products by Revenue
            -- 5.3 Bottom 5 Products by Revenue
            -- 5.4 Product Revenue Contribution
            -- 5.5 Product Quantity vs Revenue Analysis
            -- 5.6 Category-wise Sales Analysis
            -- 5.7 Product-wise Profitability Analysis
            -- 5.8 Category-wise Profitability Analysis
            -- 5.9 Products Never Ordered Analysis
            -- 5.10 Product Ranking Within Category
            -- 5.11 Frequently Sold but Low-Revenue Products
            -- 5.12 Highest-Selling Category Analysis
            -- 5.13 Product-wise Profit Margin Analysis
            -- 5.14 Product Discount Dependency Analysis
			-- 5.15 combination product analysis
            -- 5.16 abc clasification
            
-- 6. CUSTOMER ANALYSIS
      
			-- 6.1 Customer Purchase Summary
            -- 6.2 Top 10 Customers by Revenue
            -- 6.3 Customer Order Frequency Analysis
            -- 6.4 Customer Revenue Contribution Analysis
            -- 6.5 One-Time Customer Analysis
            -- 6.6 Customer-wise Average Order Value (AOV) Analysis
            -- 6.7 New vs Repeat Customer Revenue Analysis
            -- 6.8 Customer Segmentation by Purchase Value
            -- 6.9 Top Customers by Order Frequency

-- 7. CUSTOMER RETENTION ANALYSIS

			-- 7.1 Repeat Purchase Rate Analysis
            -- 7.2 Customer Retention Summary
            -- 7.3 Days Between Customer Purchases Analysis
            -- 7.4 RFM (Recency, Frequency, Monetary) Customer Segmentation
            -- 7.5 At-Risk Customer Identification
            -- 7.6 Cohort Retention Analysis
            -- 7.7 Historical Customer Lifetime Value (CLV) Analysis
            -- 7.8 Customer Retention vs Revenue Contribution Analysis

-- 8. ORDER & PAYMENT ANALYSIS

            -- 8.1 Payment Method-wise Cancellation Analysis
            -- 8.2 Order Status Distribution by Payment Method
            -- 8.3 Monthly Order Cancellation Trend
            -- 8.4 Cancelled Order Value by Payment Method
            -- 8.5 Payment Method Performance Ranking
            -- 8.6 Management Summary of Order & Payment Risks
            -- 8.7 Average Items per Order Analysis
            -- 8.8 Order Status-wise Revenue and Order Volume Analysis
            -- 8.9 overall dicount revenue analysis
-- 9. VIEWS & STORED PROCEDURES

-- 9A. VIEWS
            -- 9.1 Create Customer Sales View
            -- 9.2 Create Product Sales View
            -- 9.3 Display Customer Sales View
            -- 9.4 Display Product Sales View

-- 9B. STORED PROCEDURES

            -- 9.5 Stored Procedure with IN Parameter - Customer Orders
            -- 9.6 Stored Procedure with OUT Parameter - Customer Sales
            -- 9.7 Stored Procedure with IN Parameter - Category Sales

-- 9C. VALIDATION

		   -- 9.8 Verify Created Views
           -- 9.9 Verify Created Stored Procedures
           -- 9.10 Execute and Validate Stored Procedures

-- 10. SQL PERFORMANCE OPTIMIZATION  
           
		   -- 10.1 Existing Index Analysis
           -- 10.2 Index Creation
           -- 10.3 Query Execution Plan Analysis Using EXPLAIN
           -- 10.4 Query Performance Validation
           -- 10.5 Index Usage and Query Optimization Review
           
-- 11. MANAGEMENT INSIGHTS & RECOMMENDATIONS

		   -- 11.1 Overall Business Performance Insights
           -- 11.2 Revenue Concentration Analysis
           -- 11.3 Customer Retention & Revenue Contribution Insights
           -- 11.4 Low Performing Products Analysis
           -- 11.5 Sales & Cancellation Risk Analysis
           -- 11.6 Management Recommendations
           
-- 12.FINAL BUSINESS QUESTIONS & EXECUTIVE SUMMARY

           -- 12.1 Top 5 Customers by Net Sales
           -- 12.2 Highest-Selling Product and Category
           -- 12.3 High-Frequency Low-Value Customer Analysis
           -- 12.4 Frequently Sold but Low-Revenue Products
           -- 12.5 Overall Order Cancellation Rate
           -- 12.6 Most Frequently Used Payment Method
           -- 12.7 Highest-Sales City Analysis
           -- 12.8 Final Business Insights and Recommendations

