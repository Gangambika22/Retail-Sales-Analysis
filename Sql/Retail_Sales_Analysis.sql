/*
Project: Retail Sales Analysis
Tool: Microsoft SQL Server
Dataset: Retail Sales Dataset
Total Records: 1000

Objectives:
1. Analyse overall sales performance.
2. Identify top-performing products.
3. Compare store and regional performance.
4. Analyse monthly and yearly sales trends.
5. Evaluate discount and promotion patterns.
6. Analyse customer age and ratings.
7. Identify business insights using SQL.
*/

USE Retail_Sales;
GO



---Section 1


/* ==========================================
   1. DATA EXPLORATION AND VALIDATION
   ========================================== */

-- 1.1 View sample records
SELECT TOP 10 *
FROM dbo.Retail_Sales_Analysis;


-- 1.2 Check total number of records
SELECT COUNT(*) AS Total_Records
FROM dbo.Retail_Sales_Analysis;


-- 1.3 Check column names and data types
EXEC sp_help 'dbo.Retail_Sales_Analysis';


-- 1.4 Check missing values
SELECT
    COUNT(*) - COUNT([Date]) AS Missing_Date,
    COUNT(*) - COUNT(Store) AS Missing_Store,
    COUNT(*) - COUNT(Product) AS Missing_Product,
    COUNT(*) - COUNT(Category) AS Missing_Category,
    COUNT(*) - COUNT(Region) AS Missing_Region,
    COUNT(*) - COUNT(Units_Sold) AS Missing_Units_Sold,
    COUNT(*) - COUNT(Price) AS Missing_Price,
    COUNT(*) - COUNT(Discount) AS Missing_Discount,
    COUNT(*) - COUNT(Promotion) AS Missing_Promotion,
    COUNT(*) - COUNT(Customer_Age) AS Missing_Customer_Age,
    COUNT(*) - COUNT(Rating) AS Missing_Rating,
    COUNT(*) - COUNT(Revenue) AS Missing_Revenue
FROM dbo.Retail_Sales_Analysis;


-- 1.5 Check date range
SELECT
    MIN([Date]) AS First_Sales_Date,
    MAX([Date]) AS Last_Sales_Date
FROM dbo.Retail_Sales_Analysis;


---Section 2

/* ==========================================
   2. OVERALL SALES PERFORMANCE
   ========================================== */

-- 2.1 Calculate overall sales KPIs

SELECT
    COUNT(*) AS Total_Records,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue,
    ROUND(AVG(Price), 2) AS Average_Price,
    ROUND(AVG(Discount), 4) AS Average_Discount,
    ROUND(AVG(Rating), 2) AS Average_Rating
FROM dbo.Retail_Sales_Analysis;

---Section 3


/* ==========================================
   3. PRODUCT PERFORMANCE ANALYSIS
   ========================================== */

-- 3.1 Total revenue and units sold by product

SELECT
    Product,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue
FROM dbo.Retail_Sales_Analysis
GROUP BY Product
ORDER BY Total_Revenue DESC;


-- 3.2 Rank products based on total revenue

SELECT
    Product,
    SUM(Revenue) AS Total_Revenue,
    RANK() OVER (
        ORDER BY SUM(Revenue) DESC
    ) AS Revenue_Rank
FROM dbo.Retail_Sales_Analysis
GROUP BY Product
ORDER BY Revenue_Rank;


-- 3.3 Calculate product revenue contribution percentage

SELECT
    Product,
    SUM(Revenue) AS Total_Revenue,
    ROUND(
        SUM(Revenue) * 100.0 /
        (SELECT SUM(Revenue)
         FROM dbo.Retail_Sales_Analysis),
        2
    ) AS Revenue_Contribution_Percentage
FROM dbo.Retail_Sales_Analysis
GROUP BY Product
ORDER BY Total_Revenue DESC;


-- 3.4 Find products contributing more than 15% of total revenue

SELECT
    Product,
    SUM(Revenue) AS Total_Revenue,
    ROUND(
        SUM(Revenue) * 100.0 /
        (SELECT SUM(Revenue)
         FROM dbo.Retail_Sales_Analysis),
        2
    ) AS Revenue_Contribution_Percentage
FROM dbo.Retail_Sales_Analysis
GROUP BY Product
HAVING
    SUM(Revenue) * 100.0 /
    (SELECT SUM(Revenue)
     FROM Retail_Sales_Analysis) > 15
ORDER BY Total_Revenue DESC;


-- 3.5 Calculate cumulative revenue by product

WITH Product_Revenue AS
(
    SELECT
        Product,
        SUM(Revenue) AS Total_Revenue
    FROM dbo.Retail_Sales_Analysis
    GROUP BY Product
)
SELECT
    Product,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    ROUND(
        SUM(Total_Revenue) OVER (
            ORDER BY Total_Revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    ) AS Cumulative_Revenue
FROM Product_Revenue
ORDER BY Total_Revenue DESC;


---Section 4

/* ==========================================
   4. CATEGORY PERFORMANCE ANALYSIS
   ========================================== */

-- 4.1 Revenue and units sold by category

SELECT
    Category,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue
FROM dbo.Retail_Sales_Analysis
GROUP BY Category
ORDER BY Total_Revenue DESC;


-- 4.2 Calculate category revenue contribution percentage

SELECT
    Category,
    SUM(Revenue) AS Total_Revenue,
    ROUND(
        SUM(Revenue) * 100.0 /
        (SELECT SUM(Revenue)
         FROM dbo.Retail_Sales_Analysis),
        2
    ) AS Revenue_Contribution_Percentage
FROM dbo.Retail_Sales_Analysis
GROUP BY Category
ORDER BY Total_Revenue DESC;


-- 4.3 Rank categories based on revenue

SELECT
    Category,
    SUM(Revenue) AS Total_Revenue,
    RANK() OVER (
        ORDER BY SUM(Revenue) DESC
    ) AS Revenue_Rank
FROM dbo.Retail_Sales_Analysis
GROUP BY Category
ORDER BY Revenue_Rank;


---Section 5

/* ==========================================
   5. STORE PERFORMANCE ANALYSIS
   ========================================== */

-- 5.1 Revenue and units sold by store

SELECT
    Store,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue
FROM dbo.Retail_Sales_Analysis
GROUP BY Store
ORDER BY Total_Revenue DESC;


-- 5.2 Rank stores based on total revenue

SELECT
    Store,
    SUM(Revenue) AS Total_Revenue,
    RANK() OVER (
        ORDER BY SUM(Revenue) DESC
    ) AS Revenue_Rank
FROM dbo.Retail_Sales_Analysis
GROUP BY Store
ORDER BY Revenue_Rank;


-- 5.3 Calculate average revenue per record by store

SELECT
    Store,
    COUNT(*) AS Total_Records,
    ROUND(AVG(Revenue), 2) AS Average_Revenue
FROM dbo.Retail_Sales_Analysis
GROUP BY Store
ORDER BY Average_Revenue DESC;


-- 5.4 Find the top-performing product in each store

WITH Store_Product_Revenue AS
(
    SELECT
        Store,
        Product,
        SUM(Revenue) AS Total_Revenue,
        ROW_NUMBER() OVER (
            PARTITION BY Store
            ORDER BY SUM(Revenue) DESC,Product ASC
        ) AS Product_Rank
    FROM dbo.Retail_Sales_Analysis
    GROUP BY Store, Product
)
SELECT
    Store,
    Product,
    ROUND(Total_Revenue, 2) AS Total_Revenue
FROM Store_Product_Revenue
WHERE Product_Rank = 1
ORDER BY Store;


-- 5.5 Find the top two products in each store

WITH Store_Product_Revenue AS
(
    SELECT
        Store,
        Product,
        SUM(Revenue) AS Total_Revenue,
        ROW_NUMBER() OVER (
            PARTITION BY Store
            ORDER BY SUM(Revenue) DESC, Product
        ) AS Product_Rank
    FROM dbo.Retail_Sales_Analysis
    GROUP BY Store, Product
)
SELECT
    Store,
    Product,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Product_Rank
FROM Store_Product_Revenue
WHERE Product_Rank <= 2
ORDER BY Store, Product_Rank;


-- 5.6 Calculate product revenue contribution within each store

SELECT
    Store,
    Product,
    ROUND(SUM(Revenue), 2) AS Product_Revenue,
    ROUND(
        SUM(Revenue) * 100.0 /
        SUM(SUM(Revenue)) OVER (PARTITION BY Store),
        2
    ) AS Revenue_Contribution_Percentage
FROM dbo.Retail_Sales_Analysis
GROUP BY Store, Product
ORDER BY Store, Product_Revenue DESC;


---Section 6

/* ==========================================
   6. REGIONAL PERFORMANCE ANALYSIS
   ========================================== */

-- 6.1 Revenue and units sold by region

SELECT
    Region,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue
FROM dbo.Retail_Sales_Analysis
GROUP BY Region
ORDER BY Total_Revenue DESC;


-- 6.2 Rank regions based on total revenue

SELECT
    Region,
    SUM(Revenue) AS Total_Revenue,
    RANK() OVER (
        ORDER BY SUM(Revenue) DESC
    ) AS Revenue_Rank
FROM dbo.Retail_Sales_Analysis
GROUP BY Region
ORDER BY Revenue_Rank;


-- 6.3 Calculate regional revenue contribution percentage

SELECT
    Region,
    SUM(Revenue) AS Total_Revenue,
    ROUND(
        SUM(Revenue) * 100.0 /
        (SELECT SUM(Revenue)
         FROM dbo.Retail_Sales_Analysis),
        2
    ) AS Revenue_Contribution_Percentage
FROM dbo.Retail_Sales_Analysis
GROUP BY Region
ORDER BY Total_Revenue DESC;


-- 6.4 Find the highest-revenue product in each region

WITH Product_Region_Revenue AS
(
    SELECT
        Region,
        Product,
        SUM(Revenue) AS Total_Revenue,
        ROW_NUMBER() OVER (
            PARTITION BY Region
            ORDER BY SUM(Revenue) DESC,Product ASC
        ) AS Product_Rank
    FROM dbo.Retail_Sales_Analysis
    GROUP BY Region, Product
)
SELECT
    Region,
    Product,
    ROUND(Total_Revenue, 2) AS Total_Revenue
FROM Product_Region_Revenue
WHERE Product_Rank = 1
ORDER BY Region;


-- 6.5 Find the top two products in each region

WITH Product_Region_Revenue AS
(
    SELECT
        Region,
        Product,
        SUM(Revenue) AS Total_Revenue,
        ROW_NUMBER() OVER (
            PARTITION BY Region
            ORDER BY SUM(Revenue) DESC,Product ASC
        ) AS Product_Rank
    FROM dbo.Retail_Sales_Analysis
    GROUP BY Region, Product
)
SELECT
    Region,
    Product,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Product_Rank
FROM Product_Region_Revenue
WHERE Product_Rank <= 2
ORDER BY Region, Product_Rank;


-- 6.6 Find the highest-revenue region for each product

WITH Product_Region_Revenue AS
(
    SELECT
        Product,
        Region,
        SUM(Revenue) AS Total_Revenue,
        ROW_NUMBER() OVER (
            PARTITION BY Product
            ORDER BY SUM(Revenue) DESC
        ) AS Region_Rank
    FROM dbo.Retail_Sales_Analysis
    GROUP BY Product, Region
)
SELECT
    Product,
    Region,
    ROUND(Total_Revenue, 2) AS Total_Revenue
FROM Product_Region_Revenue
WHERE Region_Rank = 1
ORDER BY Product;

---Section 7

/* ==========================================
   7. MONTHLY AND YEARLY SALES TREND ANALYSIS
   ========================================== */

-- 7.1 Monthly sales performance

SELECT
    YEAR([Date]) AS Sales_Year,
    MONTH([Date]) AS Sales_Month,
    DATENAME(MONTH, [Date]) AS Month_Name,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold
FROM dbo.Retail_Sales_Analysis
GROUP BY
    YEAR([Date]),
    MONTH([Date]),
    DATENAME(MONTH, [Date])
ORDER BY Sales_Year, Sales_Month;


-- 7.2 Yearly sales performance

SELECT
    YEAR([Date]) AS Sales_Year,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue
FROM dbo.Retail_Sales_Analysis
GROUP BY YEAR([Date])
ORDER BY Sales_Year;


-- 7.3 Calculate year-over-year revenue growth

WITH Yearly_Revenue AS
(
    SELECT
        YEAR([Date]) AS Sales_Year,
        SUM(Revenue) AS Total_Revenue
    FROM dbo.Retail_Sales_Analysis
    GROUP BY YEAR([Date])
),
Revenue_Comparison AS
(
    SELECT
        Sales_Year,
        Total_Revenue,
        LAG(Total_Revenue) OVER (
            ORDER BY Sales_Year
        ) AS Previous_Year_Revenue
    FROM Yearly_Revenue
)
SELECT
    Sales_Year,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    ROUND(Previous_Year_Revenue, 2) AS Previous_Year_Revenue,
    ROUND(
        (Total_Revenue - Previous_Year_Revenue)
        * 100.0 / NULLIF(Previous_Year_Revenue, 0),
        2
    ) AS YoY_Growth_Percentage
FROM Revenue_Comparison
ORDER BY Sales_Year;




-- Section 8

/* ==========================================
   8. DISCOUNT AND PROMOTION ANALYSIS
   ========================================== */

-- 8.1 Discount-wise sales performance

SELECT
    Discount,
    COUNT(*) AS Total_Records,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue,
    ROUND(AVG(Rating), 2) AS Average_Rating
FROM dbo.Retail_Sales_Analysis
GROUP BY Discount
ORDER BY Discount;


-- 8.2 Overall promotion performance

SELECT
    Promotion,
    COUNT(*) AS Total_Records,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue,
    ROUND(AVG(Rating), 2) AS Average_Rating
FROM dbo.Retail_Sales_Analysis
GROUP BY Promotion
ORDER BY Promotion;


-- 8.3 Compare promotion and non-promotion revenue by product

SELECT
    Product,

    COUNT(CASE WHEN Promotion = 1 THEN 1 END)
        AS Promotion_Records,

    COUNT(CASE WHEN Promotion = 0 THEN 1 END)
        AS No_Promotion_Records,

    ROUND(
        SUM(CASE WHEN Promotion = 1 THEN Revenue ELSE 0 END), 2
    ) AS Promotion_Revenue,

    ROUND(
        SUM(CASE WHEN Promotion = 0 THEN Revenue ELSE 0 END), 2
    ) AS No_Promotion_Revenue,

    SUM(CASE WHEN Promotion = 1 THEN Units_Sold ELSE 0 END)
        AS Promotion_Units,

    SUM(CASE WHEN Promotion = 0 THEN Units_Sold ELSE 0 END)
        AS No_Promotion_Units,

    ROUND(
        AVG(CASE WHEN Promotion = 1 THEN Revenue END), 2
    ) AS Promotion_Avg_Revenue,

    ROUND(
        AVG(CASE WHEN Promotion = 0 THEN Revenue END), 2
    ) AS No_Promotion_Avg_Revenue

FROM dbo.Retail_Sales_Analysis
GROUP BY Product
ORDER BY Product;




---Section 9

/* ==========================================
   9. CUSTOMER ANALYSIS
   ========================================== */

-- 9.1 Customer age group analysis

SELECT
    CASE
        WHEN Customer_Age BETWEEN 18 AND 25 THEN '18-25'
        WHEN Customer_Age BETWEEN 26 AND 35 THEN '26-35'
        WHEN Customer_Age BETWEEN 36 AND 45 THEN '36-45'
        WHEN Customer_Age BETWEEN 46 AND 55 THEN '46-55'
        WHEN Customer_Age BETWEEN 56 AND 65 THEN '56-65'
        ELSE 'Other'
    END AS Age_Group,

    COUNT(*) AS Total_Records,
    SUM(Revenue) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue,
    ROUND(AVG(Rating), 2) AS Average_Rating

FROM dbo.Retail_Sales_Analysis
GROUP BY
    CASE
        WHEN Customer_Age BETWEEN 18 AND 25 THEN '18-25'
        WHEN Customer_Age BETWEEN 26 AND 35 THEN '26-35'
        WHEN Customer_Age BETWEEN 36 AND 45 THEN '36-45'
        WHEN Customer_Age BETWEEN 46 AND 55 THEN '46-55'
        WHEN Customer_Age BETWEEN 56 AND 65 THEN '56-65'
        ELSE 'Other'
    END
ORDER BY Age_Group;


-- 9.2 Rating-wise sales performance

SELECT
    CAST(ROUND(Rating, 1) AS DECIMAL(3,1)) AS Rating,
    COUNT(*) AS Total_Records,
    ROUND(SUM(Revenue), 2) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold,
    ROUND(AVG(Revenue), 2) AS Average_Revenue

FROM dbo.Retail_Sales_Analysis
GROUP BY CAST(ROUND(Rating, 1) AS DECIMAL(3,1))
ORDER BY Rating;


-- 9.3 Overall customer metrics

SELECT
    ROUND(AVG(Customer_Age), 2) AS Average_Customer_Age,
    ROUND(AVG(Rating), 2) AS Average_Customer_Rating,
    MIN(Customer_Age) AS Minimum_Customer_Age,
    MAX(Customer_Age) AS Maximum_Customer_Age,
    COUNT(Customer_Age) AS Records_With_Age,
    COUNT(Rating) AS Records_With_Rating

FROM dbo.Retail_Sales_Analysis;


---section 10

/* ==========================================
   10. ADVANCED BUSINESS ANALYSIS
   ========================================== */

-- 10.1 Find products with revenue above average product revenue

SELECT
    Product,
    SUM(Revenue) AS Total_Revenue
FROM dbo.Retail_Sales_Analysis
GROUP BY Product
HAVING SUM(Revenue) >
(
    SELECT AVG(Product_Revenue)
    FROM
    (
        SELECT SUM(Revenue) AS Product_Revenue
        FROM dbo.Retail_Sales_Analysis
        GROUP BY Product
    ) AS Product_Summary
)
ORDER BY Total_Revenue DESC;


-- 10.2 Compare product revenue with average product revenue

WITH Product_Revenue AS
(
    SELECT
        Product,
        SUM(Revenue) AS Total_Revenue
    FROM dbo.Retail_Sales_Analysis
    GROUP BY Product
)
SELECT
    Product,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    ROUND(AVG(Total_Revenue) OVER (), 2) AS Average_Product_Revenue,
    ROUND(
        Total_Revenue - AVG(Total_Revenue) OVER (), 2
    ) AS Revenue_Difference
FROM Product_Revenue
ORDER BY Total_Revenue DESC;


-- 10.3 Find stores with revenue above 500,000

SELECT
    Store,
    ROUND(SUM(Revenue), 2) AS Total_Revenue,
    SUM(Units_Sold) AS Total_Units_Sold
FROM dbo.Retail_Sales_Analysis
GROUP BY Store
HAVING SUM(Revenue) > 500000
ORDER BY Total_Revenue DESC;


-- 10.4 Compare yearly revenue with the next year

WITH Yearly_Revenue AS
(
    SELECT
        YEAR([Date]) AS Sales_Year,
        SUM(Revenue) AS Total_Revenue
    FROM dbo.Retail_Sales_Analysis
    GROUP BY YEAR([Date])
)
SELECT
    Sales_Year,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    ROUND(
        LEAD(Total_Revenue) OVER (ORDER BY Sales_Year), 2
    ) AS Next_Year_Revenue,
    ROUND(
        LEAD(Total_Revenue) OVER (ORDER BY Sales_Year)
        - Total_Revenue, 2
    ) AS Revenue_Difference
FROM Yearly_Revenue
ORDER BY Sales_Year;

