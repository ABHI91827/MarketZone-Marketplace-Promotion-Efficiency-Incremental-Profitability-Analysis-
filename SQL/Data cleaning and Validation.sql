-- Database creation --
CREATE DATABASE MarketZone_Analytics;

-- Database acess --
USE MarketZone_Analytics;

-- Tables --

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';


-- Verify imported row counts --

SELECT 'Customers' AS Table_Name, COUNT(*) AS Total_Rows FROM Customers
UNION ALL
SELECT 'Campaign_Assignments', COUNT(*) FROM Campaign_Assignments
UNION ALL
SELECT 'Order_Items', COUNT(*) FROM Order_Items
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Promotion_Costs', COUNT(*) FROM Promotion_Costs
UNION ALL
SELECT 'Promotion_Usage', COUNT(*) FROM Promotion_Usage
UNION ALL
SELECT 'Promotions', COUNT(*) FROM Promotions
UNION ALL
SELECT 'Returns', COUNT(*) FROM Returns
UNION ALL
SELECT 'Seller_Commissions', COUNT(*) FROM Seller_Commissions
UNION ALL
SELECT 'Sellers', COUNT(*) FROM Sellers;




-- primary key ---
select
 tc.table_name,
 tc.constraint_name,
 kcu.column_name
 from INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
 join INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
 on tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
 and tc.TABLE_SCHEMA = kcu.TABLE_SCHEMA
 where tc.CONSTRAINT_TYPE = 'primary key';


 -- pk validation ---
 
 SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT Customer_ID) AS Unique_IDs,
    COUNT(Customer_ID) AS Non_Null_IDs
FROM Customers;


SELECT 'Customers' AS Table_Name,
       COUNT(*) AS Total_Rows,
       COUNT(DISTINCT Customer_ID) AS Unique_IDs,
       COUNT(Customer_ID) AS Non_Null_IDs
FROM Customers

UNION ALL

SELECT 'Campaign_Assignments',
       COUNT(*), COUNT(DISTINCT Assignment_ID), COUNT(Assignment_ID)
FROM Campaign_Assignments

UNION ALL

SELECT 'Order_Items',
       COUNT(*), COUNT(DISTINCT Order_Item_ID), COUNT(Order_Item_ID)
FROM Order_Items

UNION ALL

SELECT 'Orders',
       COUNT(*), COUNT(DISTINCT Order_ID), COUNT(Order_ID)
FROM Orders

UNION ALL

SELECT 'Products',
       COUNT(*), COUNT(DISTINCT Product_ID), COUNT(Product_ID)
FROM Products

UNION ALL

SELECT 'Promotion_Costs',
       COUNT(*), COUNT(DISTINCT Cost_ID), COUNT(Cost_ID)
FROM Promotion_Costs

UNION ALL

SELECT 'Promotion_Usage',
       COUNT(*), COUNT(DISTINCT Usage_ID), COUNT(Usage_ID)
FROM Promotion_Usage

UNION ALL

SELECT 'Promotions',
       COUNT(*), COUNT(DISTINCT Promotion_ID), COUNT(Promotion_ID)
FROM Promotions

UNION ALL

SELECT 'Returns',
       COUNT(*), COUNT(DISTINCT Return_ID), COUNT(Return_ID)
FROM Returns

UNION ALL

SELECT 'Seller_Commissions',
       COUNT(*), COUNT(DISTINCT Commission_ID), COUNT(Commission_ID)
FROM Seller_Commissions

UNION ALL

SELECT 'Sellers',
       COUNT(*), COUNT(DISTINCT Seller_ID), COUNT(Seller_ID)
FROM Sellers;


-- Foreign key validation --

SELECT 'Orders -> Customers' AS Relationship,
       COUNT(*) AS Orphan_Records
FROM Orders o
LEFT JOIN Customers c
    ON o.Customer_ID = c.Customer_ID
WHERE c.Customer_ID IS NULL

UNION ALL

SELECT 'Order_Items -> Orders',
       COUNT(*)
FROM Order_Items oi
LEFT JOIN Orders o
    ON oi.Order_ID = o.Order_ID
WHERE o.Order_ID IS NULL

UNION ALL

SELECT 'Order_Items -> Products',
       COUNT(*)
FROM Order_Items oi
LEFT JOIN Products p
    ON oi.Product_ID = p.Product_ID
WHERE p.Product_ID IS NULL

UNION ALL

SELECT 'Order_Items -> Sellers',
       COUNT(*)
FROM Order_Items oi
LEFT JOIN Sellers s
    ON oi.Seller_ID = s.Seller_ID
WHERE s.Seller_ID IS NULL;


SELECT 'Campaign_Assignments -> Customers' AS Relationship,
       COUNT(*) AS Orphan_Records
FROM Campaign_Assignments ca
LEFT JOIN Customers c
    ON ca.Customer_ID = c.Customer_ID
WHERE c.Customer_ID IS NULL

UNION ALL

SELECT 'Campaign_Assignments -> Promotions',
       COUNT(*)
FROM Campaign_Assignments ca
LEFT JOIN Promotions p
    ON ca.Promotion_ID = p.Promotion_ID
WHERE p.Promotion_ID IS NULL

UNION ALL

SELECT 'Promotion_Usage -> Orders',
       COUNT(*)
FROM Promotion_Usage pu
LEFT JOIN Orders o
    ON pu.Order_ID = o.Order_ID
WHERE o.Order_ID IS NULL

UNION ALL

SELECT 'Promotion_Usage -> Promotions',
       COUNT(*)
FROM Promotion_Usage pu
LEFT JOIN Promotions p
    ON pu.Promotion_ID = p.Promotion_ID
WHERE p.Promotion_ID IS NULL

UNION ALL

SELECT 'Promotion_Costs -> Promotions',
       COUNT(*)
FROM Promotion_Costs pc
LEFT JOIN Promotions p
    ON pc.Promotion_ID = p.Promotion_ID
WHERE p.Promotion_ID IS NULL;



SELECT
    'Returns -> Order_Items' AS Relationship,
    COUNT(*) AS Orphan_Records
FROM Returns r
LEFT JOIN Order_Items oi
    ON r.Order_Item_ID = oi.Order_Item_ID
WHERE oi.Order_Item_ID IS NULL

UNION ALL

SELECT
    'Returns -> Orders',
    COUNT(*)
FROM Returns r
LEFT JOIN Order_Items oi
    ON r.Order_Item_ID = oi.Order_Item_ID
LEFT JOIN Orders o
    ON oi.Order_ID = o.Order_ID
WHERE o.Order_ID IS NULL

UNION ALL

SELECT
    'Seller_Commissions -> Order_Items',
    COUNT(*)
FROM Seller_Commissions sc
LEFT JOIN Order_Items oi
    ON sc.Order_Item_ID = oi.Order_Item_ID
WHERE oi.Order_Item_ID IS NULL

UNION ALL

SELECT
    'Products -> Sellers',
    COUNT(*)
FROM Products p
LEFT JOIN Sellers s
    ON p.Seller_ID = s.Seller_ID
WHERE s.Seller_ID IS NULL;



-- Business-rule validation --


SELECT
    COUNT(*) AS Total_Order_Items,

    SUM(CASE
        WHEN ABS(
            Gross_Merchandise_Value_INR -
            (Quantity * Unit_Price_INR)
        ) > 0.01
        THEN 1 ELSE 0
    END) AS GMV_Mismatches,

    SUM(CASE
        WHEN Seller_Funded_Discount_INR < 0
          OR Platform_Funded_Discount_INR < 0
        THEN 1 ELSE 0
    END) AS Negative_Discount_Records,

    SUM(CASE
        WHEN Seller_Funded_Discount_INR +
             Platform_Funded_Discount_INR
             > Gross_Merchandise_Value_INR + 0.01
        THEN 1 ELSE 0
    END) AS Discount_Exceeds_GMV

FROM Order_Items;


-- Commission calculation validation --


SELECT
    COUNT(*) AS Total_Order_Items,

    SUM(CASE
        WHEN ABS(
            Commission_Base_INR -
            (Gross_Merchandise_Value_INR -
             Seller_Funded_Discount_INR)
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Commission_Base_Mismatches,

    SUM(CASE
        WHEN ABS(
            Commission_Amount_INR -
            (Commission_Base_INR * Commission_Rate)
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Commission_Amount_Mismatches

FROM Order_Items;


-- Validate commission table against order items --


SELECT
    COUNT(*) AS Total_Commission_Records,

    SUM(CASE
        WHEN ABS(
            sc.Commission_Base_INR -
            oi.Commission_Base_INR
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Commission_Base_Mismatches,

    SUM(CASE
        WHEN ABS(
            sc.Commission_Amount_INR -
            oi.Commission_Amount_INR
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Commission_Amount_Mismatches

FROM Seller_Commissions sc
INNER JOIN Order_Items oi
    ON sc.Order_Item_ID = oi.Order_Item_ID;




-- Return and refund validation --


SELECT
    COUNT(*) AS Total_Returns,

    SUM(CASE
        WHEN r.Refund_Amount_INR >
             (oi.Gross_Merchandise_Value_INR
              - oi.Seller_Funded_Discount_INR
              - oi.Platform_Funded_Discount_INR) + 0.01
        THEN 1 ELSE 0
    END) AS Refund_Exceeds_Net_Item_Value,

    SUM(CASE
        WHEN ABS(
            r.Commission_Reversal_INR -
            oi.Commission_Amount_INR
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Commission_Reversal_Mismatches,

    SUM(CASE
        WHEN r.Return_Date < o.Order_Date
        THEN 1 ELSE 0
    END) AS Return_Before_Order

FROM Returns r
INNER JOIN Order_Items oi
    ON r.Order_Item_ID = oi.Order_Item_ID
INNER JOIN Orders o
    ON oi.Order_ID = o.Order_ID;

    -- Investigate the 588 exceptions --

SELECT TOP 20
    r.Return_ID,
    r.Order_Item_ID,
    r.Refund_Amount_INR,
    oi.Gross_Merchandise_Value_INR,
    oi.Seller_Funded_Discount_INR,
    oi.Platform_Funded_Discount_INR,

    (
        oi.Gross_Merchandise_Value_INR
        - oi.Seller_Funded_Discount_INR
        - oi.Platform_Funded_Discount_INR
    ) AS Expected_Net_Item_Value,

    (
        r.Refund_Amount_INR -
        (
            oi.Gross_Merchandise_Value_INR
            - oi.Seller_Funded_Discount_INR
            - oi.Platform_Funded_Discount_INR
        )
    ) AS Refund_Difference

FROM Returns r
INNER JOIN Order_Items oi
    ON r.Order_Item_ID = oi.Order_Item_ID

WHERE r.Refund_Amount_INR >
      (
          oi.Gross_Merchandise_Value_INR
          - oi.Seller_Funded_Discount_INR
          - oi.Platform_Funded_Discount_INR
      ) + 0.01

ORDER BY Refund_Difference DESC;




SELECT
    COUNT(*) AS Total_Exceptions,

    SUM(CASE
        WHEN ABS(
            r.Refund_Amount_INR -
            oi.Gross_Merchandise_Value_INR
        ) <= 0.01
        THEN 1 ELSE 0
    END) AS Refund_Equals_GMV,

    SUM(CASE
        WHEN ABS(
            (r.Refund_Amount_INR -
             oi.Gross_Merchandise_Value_INR)
            - 0
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Other_Patterns,

    SUM(r.Refund_Amount_INR) AS Total_Refund_Amount

FROM Returns r
INNER JOIN Order_Items oi
    ON r.Order_Item_ID = oi.Order_Item_ID

WHERE r.Refund_Amount_INR >
      (oi.Gross_Merchandise_Value_INR
       - oi.Seller_Funded_Discount_INR
       - oi.Platform_Funded_Discount_INR) + 0.01;


-- Investigate the remaining 17 records --
SELECT
    r.Return_ID,
    r.Order_Item_ID,
    r.Refund_Amount_INR,
    oi.Gross_Merchandise_Value_INR,
    oi.Seller_Funded_Discount_INR,
    oi.Platform_Funded_Discount_INR,

    oi.Gross_Merchandise_Value_INR
      - oi.Seller_Funded_Discount_INR
      - oi.Platform_Funded_Discount_INR
      AS Expected_Net_Item_Value,

    r.Refund_Amount_INR
      - oi.Gross_Merchandise_Value_INR
      AS Difference_From_GMV

FROM Returns r
JOIN Order_Items oi
    ON r.Order_Item_ID = oi.Order_Item_ID

WHERE r.Refund_Amount_INR >
      oi.Gross_Merchandise_Value_INR
      - oi.Seller_Funded_Discount_INR
      - oi.Platform_Funded_Discount_INR + 0.01

AND ABS(
    r.Refund_Amount_INR -
    oi.Gross_Merchandise_Value_INR
) > 0.01

ORDER BY r.Return_ID;




SELECT
    COUNT(*) AS Exception_Records,

    SUM(
        r.Refund_Amount_INR -
        (
            oi.Gross_Merchandise_Value_INR
            - oi.Seller_Funded_Discount_INR
            - oi.Platform_Funded_Discount_INR
        )
    ) AS Total_Excess_Refund_INR,

    AVG(
        r.Refund_Amount_INR -
        (
            oi.Gross_Merchandise_Value_INR
            - oi.Seller_Funded_Discount_INR
            - oi.Platform_Funded_Discount_INR
        )
    ) AS Average_Excess_Refund_INR,

    MAX(
        r.Refund_Amount_INR -
        (
            oi.Gross_Merchandise_Value_INR
            - oi.Seller_Funded_Discount_INR
            - oi.Platform_Funded_Discount_INR
        )
    ) AS Maximum_Excess_Refund_INR

FROM Returns r
JOIN Order_Items oi
    ON r.Order_Item_ID = oi.Order_Item_ID

WHERE r.Refund_Amount_INR >
      (
          oi.Gross_Merchandise_Value_INR
          - oi.Seller_Funded_Discount_INR
          - oi.Platform_Funded_Discount_INR
      ) + 0.01;



-- Promotion usage and discount reconciliation --

SELECT
    COUNT(*) AS Total_Promotion_Usage,

    SUM(CASE
        WHEN ABS(
            pu.Discount_Amount_INR -
            (oi.Seller_Funded_Discount_INR +
             oi.Platform_Funded_Discount_INR)
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Discount_Mismatches

FROM Promotion_Usage pu
INNER JOIN Order_Items oi
    ON pu.Order_Item_ID = oi.Order_Item_ID;


EXEC sp_help 'Promotion_Usage';


-- Run promotion discount reconciliation --

SELECT
    COUNT(*) AS Total_Usage_Records,

    SUM(CASE
        WHEN ABS(pu.Discount_Applied_INR -
                 (oi.Seller_Funded_Discount_INR +
                  oi.Platform_Funded_Discount_INR)) > 0.01
        THEN 1 ELSE 0
    END) AS Discount_Mismatches,

    SUM(CASE
        WHEN oi.Order_Item_ID IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Order_Items

FROM Promotion_Usage pu
LEFT JOIN Order_Items oi
    ON pu.Order_Item_ID = oi.Order_Item_ID;


-- Campaign assignment validation --

SELECT
    Promotion_ID,
    COUNT(*) AS Total_Assignments,
    SUM(CASE WHEN Group_Type = 'Treatment' THEN 1 ELSE 0 END) AS Treatment_Count,
    SUM(CASE WHEN Group_Type = 'Control' THEN 1 ELSE 0 END) AS Control_Count
FROM Campaign_Assignments
GROUP BY Promotion_ID
ORDER BY Promotion_ID;


-- Customer uniqueness and group validation -- 

SELECT
    COUNT(*) AS Total_Assignments,
    COUNT(DISTINCT Customer_ID) AS Unique_Customers,
    COUNT(*) - COUNT(DISTINCT Customer_ID) AS Duplicate_Customer_Assignments,
    SUM(CASE
        WHEN Group_Type NOT IN ('Treatment', 'Control')
        THEN 1 ELSE 0
    END) AS Invalid_Group_Labels
FROM Campaign_Assignments;

-- Promotion funding rules --

-- Run promotion funding validation --


SELECT
    p.Funding_Type,
    COUNT(*) AS Total_Order_Items,

    SUM(CASE
        WHEN p.Funding_Type = 'Seller'
             AND oi.Platform_Funded_Discount_INR = 0
        THEN 0

        WHEN p.Funding_Type = 'Platform'
             AND oi.Seller_Funded_Discount_INR = 0
        THEN 0

        WHEN p.Funding_Type = 'Shared'
             AND oi.Seller_Funded_Discount_INR > 0
             AND oi.Platform_Funded_Discount_INR > 0
        THEN 0

        ELSE 1
    END) AS Funding_Mismatches

FROM Order_Items oi
INNER JOIN Promotion_Usage pu
    ON oi.Order_Item_ID = pu.Order_Item_ID
INNER JOIN Promotions p
    ON pu.Promotion_ID = p.Promotion_ID

GROUP BY p.Funding_Type;


-- Order and order-item status consistency --

SELECT
    'Orders' AS Table_Name,
    Order_Status AS Status_Value,
    COUNT(*) AS Record_Count
FROM Orders
GROUP BY Order_Status

UNION ALL

SELECT
    'Order_Items',
    Order_Item_Status,
    COUNT(*)
FROM Order_Items
GROUP BY Order_Item_Status;

-- Validate order and item status consistency --

SELECT
    o.Order_Status,
    oi.Order_Item_Status,
    COUNT(*) AS Item_Count
FROM Orders o
INNER JOIN Order_Items oi
    ON o.Order_ID = oi.Order_ID
GROUP BY
    o.Order_Status,
    oi.Order_Item_Status
ORDER BY
    o.Order_Status,
    oi.Order_Item_Status;

-- Date consistency --

SELECT
    COUNT(*) AS Total_Promotions,
    SUM(CASE WHEN Start_Date > End_Date THEN 1 ELSE 0 END)
        AS Invalid_Promotion_Date_Ranges
FROM Promotions;

-- Validate promotion usage dates --

SELECT
    COUNT(*) AS Total_Usage_Records,

    SUM(CASE
        WHEN o.Order_Date < p.Start_Date
          OR o.Order_Date > p.End_Date
        THEN 1 ELSE 0
    END) AS Usage_Outside_Promotion_Period

FROM Promotion_Usage pu
INNER JOIN Promotions p
    ON pu.Promotion_ID = p.Promotion_ID
INNER JOIN Orders o
    ON pu.Order_ID = o.Order_ID;


-- Validate order date range --

SELECT
    MIN(Order_Date) AS First_Order_Date,
    MAX(Order_Date) AS Last_Order_Date,
    COUNT(*) AS Total_Orders,
    SUM(CASE
        WHEN Order_Date < '2026-07-01'
          OR Order_Date >= '2027-01-01'
        THEN 1 ELSE 0
    END) AS Orders_Outside_Period
FROM Orders;

-- Check negative financial values --

SELECT
    COUNT(*) AS Total_Order_Items,

    SUM(CASE WHEN Unit_Price_INR < 0 THEN 1 ELSE 0 END)
        AS Negative_Unit_Prices,

    SUM(CASE WHEN Gross_Merchandise_Value_INR < 0 THEN 1 ELSE 0 END)
        AS Negative_GMV,

    SUM(CASE WHEN Seller_Funded_Discount_INR < 0 THEN 1 ELSE 0 END)
        AS Negative_Seller_Discounts,

    SUM(CASE WHEN Platform_Funded_Discount_INR < 0 THEN 1 ELSE 0 END)
        AS Negative_Platform_Discounts,

    SUM(CASE WHEN Commission_Amount_INR < 0 THEN 1 ELSE 0 END)
        AS Negative_Commissions,

    SUM(CASE WHEN Payment_Processing_Cost_INR < 0 THEN 1 ELSE 0 END)
        AS Negative_Processing_Costs,

    SUM(CASE WHEN Shipping_Subsidy_INR < 0 THEN 1 ELSE 0 END)
        AS Negative_Shipping_Subsidies

FROM Order_Items;

-- Validate discount and commission rates --

SELECT
    COUNT(*) AS Total_Order_Items,

    SUM(CASE
        WHEN Commission_Rate < 0 OR Commission_Rate > 1
        THEN 1 ELSE 0
    END) AS Invalid_Commission_Rates,

    SUM(CASE
        WHEN Seller_Funded_Discount_INR
             + Platform_Funded_Discount_INR
             > Gross_Merchandise_Value_INR
        THEN 1 ELSE 0
    END) AS Discount_Exceeds_GMV,

    SUM(CASE
        WHEN Commission_Base_INR < 0
        THEN 1 ELSE 0
    END) AS Negative_Commission_Bases

FROM Order_Items;


SELECT TOP 10
    p.Promotion_ID,
    p.Funding_Type,
    p.Discount_Percent,
    pu.Discount_Applied_INR,
    oi.Gross_Merchandise_Value_INR,
    oi.Seller_Funded_Discount_INR,
    oi.Platform_Funded_Discount_INR
FROM Promotion_Usage pu
INNER JOIN Promotions p
    ON pu.Promotion_ID = p.Promotion_ID
INNER JOIN Order_Items oi
    ON pu.Order_Item_ID = oi.Order_Item_ID
ORDER BY p.Promotion_ID;


-- Promotion discount percentage --

SELECT
    COUNT(*) AS Total_Usage_Records,

    SUM(CASE
        WHEN ABS(
            pu.Discount_Applied_INR -
            ROUND(
                oi.Gross_Merchandise_Value_INR
                * p.Discount_Percent / 100.0,
                2
            )
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Discount_Percentage_Mismatches,

    SUM(CASE
        WHEN ABS(
            pu.Discount_Applied_INR -
            ROUND(
                oi.Gross_Merchandise_Value_INR
                * p.Discount_Percent / 100.0,
                2
            ) 
        ) <= 0.01
        THEN 1 ELSE 0
    END) AS Matching_Records

FROM Promotion_Usage pu
INNER JOIN Promotions p
    ON pu.Promotion_ID = p.Promotion_ID
INNER JOIN Order_Items oi
    ON pu.Order_Item_ID = oi.Order_Item_ID;