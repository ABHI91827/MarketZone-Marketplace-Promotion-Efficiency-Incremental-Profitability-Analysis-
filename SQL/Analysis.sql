-- SQL Business Analysis --
USE MarketZone_Analytics;

SELECT
    COUNT(DISTINCT o.Order_ID) AS Total_Orders,

    COUNT(DISTINCT o.Customer_ID) AS Unique_Customers,

    SUM(oi.Gross_Merchandise_Value_INR) AS Total_GMV,

    SUM(oi.Commission_Amount_INR) AS Total_Commission_Revenue,

    SUM(oi.Seller_Funded_Discount_INR) AS Seller_Funded_Discounts,

    SUM(oi.Platform_Funded_Discount_INR) AS Platform_Funded_Discounts,

    SUM(oi.Payment_Processing_Cost_INR) AS Payment_Processing_Cost,

    SUM(oi.Shipping_Subsidy_INR) AS Shipping_Subsidy

FROM Orders o
INNER JOIN Order_Items oi
    ON o.Order_ID = oi.Order_ID;



-- How much GMV and commission revenue comes from Delivered versus Cancelled orders --

SELECT
    o.Order_Status,
    COUNT(DISTINCT o.Order_ID) AS Total_Orders,
    COUNT(oi.Order_Item_ID) AS Total_Order_Items,
    SUM(oi.Gross_Merchandise_Value_INR) AS Total_GMV,
    SUM(oi.Commission_Amount_INR) AS Commission_Revenue,
    SUM(oi.Platform_Funded_Discount_INR) AS Platform_Discounts,
    SUM(oi.Payment_Processing_Cost_INR) AS Processing_Cost,
    SUM(oi.Shipping_Subsidy_INR) AS Shipping_Subsidy
FROM Orders o
INNER JOIN Order_Items oi
    ON o.Order_ID = oi.Order_ID
GROUP BY o.Order_Status;

-- Investigate cancelled order financial values --

SELECT
    COUNT(*) AS Cancelled_Order_Items,

    SUM(CASE
        WHEN Gross_Merchandise_Value_INR > 0
        THEN 1 ELSE 0
    END) AS Items_With_GMV,


    SUM(CASE
        WHEN Commission_Amount_INR > 0
        THEN 1 ELSE 0
    END) AS Items_With_Commission,

    SUM(CASE
        WHEN Payment_Processing_Cost_INR > 0
        THEN 1 ELSE 0
    END) AS Items_With_Processing_Cost,

    SUM(CASE
        WHEN Shipping_Subsidy_INR > 0
        THEN 1 ELSE 0
    END) AS Items_With_Shipping_Subsidy

FROM Order_Items
WHERE Order_Item_Status = 'Cancelled';


-- Were cancelled items returned --

SELECT
    COUNT(*) AS Cancelled_Order_Items,

    COUNT(r.Return_ID) AS Cancelled_Items_With_Returns,

    SUM(CASE
        WHEN r.Return_ID IS NULL THEN 1
        ELSE 0
    END) AS Cancelled_Items_Without_Returns,

    SUM(ISNULL(r.Refund_Amount_INR, 0))
        AS Refund_Amount,

    SUM(ISNULL(r.Return_Logistics_Cost_INR, 0))
        AS Return_Logistics_Cost,

    SUM(ISNULL(r.Commission_Reversal_INR, 0))
        AS Commission_Reversal

FROM Order_Items oi
LEFT JOIN Returns r
    ON oi.Order_Item_ID = r.Order_Item_ID
WHERE oi.Order_Item_Status = 'Cancelled';


-- Cancellation cost exposure --

SELECT
    SUM(Gross_Merchandise_Value_INR) AS Cancelled_GMV,

    SUM(Commission_Amount_INR) AS Recorded_Commission,

    SUM(Payment_Processing_Cost_INR) AS Processing_Cost,

    SUM(Shipping_Subsidy_INR) AS Shipping_Subsidy,

    COUNT(CASE
        WHEN Shipping_Subsidy_INR > 0 THEN 1
    END) AS Items_With_Shipping_Subsidy

FROM Order_Items
WHERE Order_Item_Status = 'Cancelled';


-- Investigate delivered orders with returns--

SELECT
    COUNT(*) AS Total_Delivered_Items,

    COUNT(r.Return_ID) AS Returned_Items,

    SUM(CASE
        WHEN r.Return_ID IS NULL THEN 1
        ELSE 0
    END) AS Non_Returned_Items,

    SUM(ISNULL(r.Refund_Amount_INR, 0)) AS Total_Refunds,

    SUM(ISNULL(r.Return_Logistics_Cost_INR, 0))
        AS Return_Logistics_Cost,

    SUM(ISNULL(r.Commission_Reversal_INR, 0))
        AS Commission_Reversal

FROM Order_Items oi
LEFT JOIN Returns r
    ON oi.Order_Item_ID = r.Order_Item_ID
WHERE oi.Order_Item_Status = 'Fulfilled';


-- Investigate promotion expenses --


SELECT
    Expense_Type,
    Payer,
    COUNT(*) AS Total_Records,
    SUM(Expense_Amount_INR) AS Total_Expense
FROM Promotion_Costs
GROUP BY
    Expense_Type,
    Payer
ORDER BY
    Expense_Type,
    Payer;

    -- Promotion-level Expense Distribution. --

SELECT
    p.Promotion_ID,
    p.Campaign_Name,
    p.Promotion_Type,
    p.Funding_Type,
    SUM(pc.Expense_Amount_INR) AS Campaign_Expense
FROM Promotions p
INNER JOIN Promotion_Costs pc
    ON p.Promotion_ID = pc.Promotion_ID
GROUP BY
    p.Promotion_ID,
    p.Campaign_Name,
    p.Promotion_Type,
    p.Funding_Type
ORDER BY Campaign_Expense DESC;

-- Campaign spending by promotion type --

SELECT
    p.Promotion_Type,
    COUNT(DISTINCT p.Promotion_ID) AS Total_Campaigns,
    SUM(pc.Expense_Amount_INR) AS Total_Campaign_Expense,
    AVG(pc.Expense_Amount_INR) AS Average_Campaign_Expense,
    MAX(pc.Expense_Amount_INR) AS Highest_Campaign_Expense,
    MIN(pc.Expense_Amount_INR) AS Lowest_Campaign_Expense
FROM Promotions p
INNER JOIN Promotion_Costs pc
    ON p.Promotion_ID = pc.Promotion_ID
GROUP BY
    p.Promotion_Type
ORDER BY Total_Campaign_Expense DESC;


-- Promotion-level discount and order performance --
SELECT
    p.Promotion_ID,
    p.Campaign_Name,
    p.Promotion_Type,

    COUNT(DISTINCT o.Order_ID) AS Total_Orders,

    SUM(oi.Gross_Merchandise_Value_INR) AS Total_GMV,

    SUM(oi.Seller_Funded_Discount_INR)
        AS Seller_Funded_Discount,

    SUM(oi.Platform_Funded_Discount_INR)
        AS Platform_Funded_Discount,

    SUM(oi.Commission_Amount_INR)
        AS Commission_Revenue

FROM Promotions p

INNER JOIN Promotion_Usage pu
    ON p.Promotion_ID = pu.Promotion_ID

INNER JOIN Order_Items oi
    ON pu.Order_Item_ID = oi.Order_Item_ID

INNER JOIN Orders o
    ON oi.Order_ID = o.Order_ID

WHERE o.Order_Status = 'Delivered'

GROUP BY
    p.Promotion_ID,
    p.Campaign_Name,
    p.Promotion_Type

ORDER BY Total_GMV DESC;

-- Compare Treatment vs Control --


SELECT
    ca.Promotion_ID,
    ca.Group_Type,

    COUNT(DISTINCT ca.Customer_ID) AS Assigned_Customers,

    COUNT(DISTINCT o.Order_ID) AS Total_Orders,

    COUNT(DISTINCT o.Customer_ID) AS Customers_Who_Ordered,

    SUM(oi.Gross_Merchandise_Value_INR) AS Total_GMV,

    SUM(oi.Commission_Amount_INR) AS Commission_Revenue

FROM Campaign_Assignments ca

LEFT JOIN Orders o
    ON ca.Customer_ID = o.Customer_ID
    AND o.Order_Date >= (
        SELECT Start_Date
        FROM Promotions p
        WHERE p.Promotion_ID = ca.Promotion_ID
    )
    AND o.Order_Date <= (
        SELECT End_Date
        FROM Promotions p
        WHERE p.Promotion_ID = ca.Promotion_ID
    )
    AND o.Order_Status = 'Delivered'

LEFT JOIN Order_Items oi
    ON o.Order_ID = oi.Order_ID

GROUP BY
    ca.Promotion_ID,
    ca.Group_Type

ORDER BY
    ca.Promotion_ID,
    ca.Group_Type;




-- Overall Treatment vs Control comparison --
  

SELECT
    ca.Group_Type,

    COUNT(DISTINCT ca.Customer_ID) AS Assigned_Customers,

    COUNT(DISTINCT o.Order_ID) AS Total_Orders,

    COUNT(DISTINCT o.Customer_ID) AS Customers_Who_Ordered,

    CAST(
        COUNT(DISTINCT o.Customer_ID) * 100.0
        / COUNT(DISTINCT ca.Customer_ID)
        AS DECIMAL(10,2)
    ) AS Customer_Order_Rate,

    SUM(oi.Gross_Merchandise_Value_INR) AS Total_GMV,

    CAST(
        SUM(oi.Gross_Merchandise_Value_INR) / COUNT(DISTINCT ca.Customer_ID)
        AS DECIMAL(18,2)
    ) AS GMV_Per_Assigned_Customer,

    SUM(oi.Commission_Amount_INR) AS Commission_Revenue

FROM Campaign_Assignments ca

INNER JOIN Promotions p
    ON ca.Promotion_ID = p.Promotion_ID

LEFT JOIN Orders o
    ON ca.Customer_ID = o.Customer_ID
    AND o.Order_Date >= p.Start_Date
    AND o.Order_Date <= p.End_Date
    AND o.Order_Status = 'Delivered'

LEFT JOIN Order_Items oi
    ON o.Order_ID = oi.Order_ID

GROUP BY ca.Group_Type;

-- Calculate contribution profit by customer group --

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'Order_Items',
    'Returns',
    'Promotion_Costs'
)
ORDER BY
    TABLE_NAME,
    ORDINAL_POSITION;


    -- Build campaign-level financial performance --

    WITH Customer_Performance AS
(
    SELECT
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID,

        COALESCE(SUM(oi.Commission_Amount_INR), 0)
            AS Commission_Revenue,

        COALESCE(SUM(oi.Platform_Funded_Discount_INR), 0)
            AS Platform_Discounts,

        COALESCE(SUM(oi.Payment_Processing_Cost_INR), 0)
            AS Processing_Cost,

        COALESCE(SUM(oi.Shipping_Subsidy_INR), 0)
            AS Shipping_Subsidy,

        COALESCE(SUM(r.Return_Logistics_Cost_INR), 0)
            AS Return_Logistics_Cost,

        COALESCE(SUM(r.Commission_Reversal_INR), 0)
            AS Commission_Reversals

    FROM Campaign_Assignments ca

    INNER JOIN Promotions p
        ON ca.Promotion_ID = p.Promotion_ID

    LEFT JOIN Orders o
        ON ca.Customer_ID = o.Customer_ID
        AND o.Order_Date BETWEEN p.Start_Date AND p.End_Date
        AND o.Order_Status = 'Delivered'

    LEFT JOIN Order_Items oi
        ON o.Order_ID = oi.Order_ID

    LEFT JOIN Returns r
        ON oi.Order_Item_ID = r.Order_Item_ID

    GROUP BY
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID
)

SELECT
    Promotion_ID,
    Group_Type,

    COUNT(*) AS Assigned_Customers,

    SUM(Commission_Revenue) AS Commission_Revenue,

    SUM(Platform_Discounts) AS Platform_Discounts,

    SUM(Processing_Cost) AS Processing_Cost,

    SUM(Shipping_Subsidy) AS Shipping_Subsidy,

    SUM(Return_Logistics_Cost) AS Return_Logistics_Cost,

    SUM(Commission_Reversals) AS Commission_Reversals,

    SUM(
        Commission_Revenue
        - Platform_Discounts
        - Processing_Cost
        - Shipping_Subsidy
        - Return_Logistics_Cost
        - Commission_Reversals
    ) AS Operating_Contribution

FROM Customer_Performance

GROUP BY
    Promotion_ID,
    Group_Type

ORDER BY
    Promotion_ID,
    Group_Type;



    SELECT
    Order_Item_ID,
    COUNT(*) AS Return_Record_Count
FROM Returns
GROUP BY Order_Item_ID
HAVING COUNT(*) > 1
ORDER BY Return_Record_Count DESC;


-- Calculate incremental contribution profit --

WITH Customer_Performance AS
(
    SELECT
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID,

        COALESCE(SUM(oi.Commission_Amount_INR), 0)
            AS Commission_Revenue,

        COALESCE(SUM(oi.Platform_Funded_Discount_INR), 0)
            AS Platform_Discounts,

        COALESCE(SUM(oi.Payment_Processing_Cost_INR), 0)
            AS Processing_Cost,

        COALESCE(SUM(oi.Shipping_Subsidy_INR), 0)
            AS Shipping_Subsidy,

        COALESCE(SUM(r.Return_Logistics_Cost_INR), 0)
            AS Return_Logistics_Cost,

        COALESCE(SUM(r.Commission_Reversal_INR), 0)
            AS Commission_Reversals

    FROM Campaign_Assignments ca

    INNER JOIN Promotions p
        ON ca.Promotion_ID = p.Promotion_ID

    LEFT JOIN Orders o
        ON ca.Customer_ID = o.Customer_ID
        AND o.Order_Date BETWEEN p.Start_Date AND p.End_Date
        AND o.Order_Status = 'Delivered'

    LEFT JOIN Order_Items oi
        ON o.Order_ID = oi.Order_ID

    LEFT JOIN Returns r
        ON oi.Order_Item_ID = r.Order_Item_ID

    GROUP BY
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID
),

Group_Contribution AS
(
    SELECT
        Promotion_ID,
        Group_Type,
        COUNT(*) AS Assigned_Customers,

        SUM(
            Commission_Revenue
            - Platform_Discounts
            - Processing_Cost
            - Shipping_Subsidy
            - Return_Logistics_Cost
            - Commission_Reversals
        ) AS Operating_Contribution

    FROM Customer_Performance

    GROUP BY
        Promotion_ID,
        Group_Type
),

Campaign_Expenses AS
(
    SELECT
        Promotion_ID,
        SUM(Expense_Amount_INR) AS Campaign_Expense

    FROM Promotion_Costs

    WHERE Payer = 'Platform'

    GROUP BY Promotion_ID
)

SELECT
    gc.Promotion_ID,

    MAX(CASE
        WHEN gc.Group_Type = 'Control'
        THEN gc.Assigned_Customers
    END) AS Control_Customers,

    MAX(CASE
        WHEN gc.Group_Type = 'Treatment'
        THEN gc.Assigned_Customers
    END) AS Treatment_Customers,

    MAX(CASE
        WHEN gc.Group_Type = 'Control'
        THEN gc.Operating_Contribution
    END) AS Control_Contribution,

    MAX(CASE
        WHEN gc.Group_Type = 'Treatment'
        THEN gc.Operating_Contribution
    END) AS Treatment_Contribution,

    CAST(
        MAX(CASE
            WHEN gc.Group_Type = 'Treatment'
            THEN gc.Operating_Contribution * 1.0
                 / NULLIF(gc.Assigned_Customers, 0)
        END)
        -
        MAX(CASE
            WHEN gc.Group_Type = 'Control'
            THEN gc.Operating_Contribution * 1.0
                 / NULLIF(gc.Assigned_Customers, 0)
        END)
        AS DECIMAL(18,2)
    ) AS Incremental_Contribution_Per_Customer,

    CAST(
        (
            MAX(CASE
                WHEN gc.Group_Type = 'Treatment'
                THEN gc.Operating_Contribution * 1.0
                     / NULLIF(gc.Assigned_Customers, 0)
            END)
            -
            MAX(CASE
                WHEN gc.Group_Type = 'Control'
                THEN gc.Operating_Contribution * 1.0
                     / NULLIF(gc.Assigned_Customers, 0)
            END)
        )
        *
        MAX(CASE
            WHEN gc.Group_Type = 'Treatment'
            THEN gc.Assigned_Customers
        END)
        AS DECIMAL(18,2)
    ) AS Incremental_Contribution,

    COALESCE(MAX(ce.Campaign_Expense), 0)
        AS Campaign_Expense,

    CAST(
        (
            MAX(CASE
                WHEN gc.Group_Type = 'Treatment'
                THEN gc.Operating_Contribution * 1.0
                     / NULLIF(gc.Assigned_Customers, 0)
            END)
            -
            MAX(CASE
                WHEN gc.Group_Type = 'Control'
                THEN gc.Operating_Contribution * 1.0
                     / NULLIF(gc.Assigned_Customers, 0)
            END)
        )
        *
        MAX(CASE
            WHEN gc.Group_Type = 'Treatment'
            THEN gc.Assigned_Customers
        END)
        - COALESCE(MAX(ce.Campaign_Expense), 0)
        AS DECIMAL(18,2)
    ) AS Net_Incremental_Profit

FROM Group_Contribution gc

LEFT JOIN Campaign_Expenses ce
    ON gc.Promotion_ID = ce.Promotion_ID

GROUP BY
    gc.Promotion_ID

ORDER BY
    Net_Incremental_Profit DESC;



-- Promotion-type profitability analysis --

WITH Customer_Performance AS
(
    SELECT
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID,

        COALESCE(SUM(oi.Commission_Amount_INR), 0) AS Commission_Revenue,
        COALESCE(SUM(oi.Platform_Funded_Discount_INR), 0) AS Platform_Discounts,
        COALESCE(SUM(oi.Payment_Processing_Cost_INR), 0) AS Processing_Cost,
        COALESCE(SUM(oi.Shipping_Subsidy_INR), 0) AS Shipping_Subsidy,
        COALESCE(SUM(r.Return_Logistics_Cost_INR), 0) AS Return_Logistics_Cost,
        COALESCE(SUM(r.Commission_Reversal_INR), 0) AS Commission_Reversals

    FROM Campaign_Assignments ca

    INNER JOIN Promotions p
        ON ca.Promotion_ID = p.Promotion_ID

    LEFT JOIN Orders o
        ON ca.Customer_ID = o.Customer_ID
        AND o.Order_Date BETWEEN p.Start_Date AND p.End_Date
        AND o.Order_Status = 'Delivered'

    LEFT JOIN Order_Items oi
        ON o.Order_ID = oi.Order_ID

    LEFT JOIN Returns r
        ON oi.Order_Item_ID = r.Order_Item_ID

    GROUP BY
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID
),

Group_Contribution AS
(
    SELECT
        Promotion_ID,
        Group_Type,
        COUNT(*) AS Assigned_Customers,

        SUM(
            Commission_Revenue
            - Platform_Discounts
            - Processing_Cost
            - Shipping_Subsidy
            - Return_Logistics_Cost
            - Commission_Reversals
        ) AS Operating_Contribution

    FROM Customer_Performance

    GROUP BY
        Promotion_ID,
        Group_Type
),

Campaign_Expenses AS
(
    SELECT
        Promotion_ID,
        SUM(Expense_Amount_INR) AS Campaign_Expense
    FROM Promotion_Costs
    WHERE Payer = 'Platform'
    GROUP BY Promotion_ID
),

Campaign_Results AS
(
    SELECT
        gc.Promotion_ID,

        (
            MAX(CASE WHEN Group_Type = 'Treatment'
                THEN Operating_Contribution * 1.0 / Assigned_Customers END)
            -
            MAX(CASE WHEN Group_Type = 'Control'
                THEN Operating_Contribution * 1.0 / Assigned_Customers END)
        ) *
        MAX(CASE WHEN Group_Type = 'Treatment'
            THEN Assigned_Customers END) AS Incremental_Contribution,

        COALESCE(MAX(ce.Campaign_Expense), 0) AS Campaign_Expense

    FROM Group_Contribution gc

    LEFT JOIN Campaign_Expenses ce
        ON gc.Promotion_ID = ce.Promotion_ID

    GROUP BY gc.Promotion_ID
)

SELECT
    p.Promotion_Type,

    COUNT(*) AS Total_Campaigns,

    SUM(cr.Incremental_Contribution) AS Total_Incremental_Contribution,

    SUM(cr.Campaign_Expense) AS Total_Campaign_Expense,

    SUM(
        cr.Incremental_Contribution - cr.Campaign_Expense
    ) AS Net_Incremental_Profit,

    SUM(CASE
        WHEN cr.Incremental_Contribution - cr.Campaign_Expense > 0
        THEN 1 ELSE 0
    END) AS Profitable_Campaigns

FROM Campaign_Results cr

INNER JOIN Promotions p
    ON cr.Promotion_ID = p.Promotion_ID

GROUP BY p.Promotion_Type

ORDER BY Net_Incremental_Profit DESC;


-- Category-level profitability analysis --

-- Compare Treatment vs Control by product category --


WITH Customer_Category_Performance AS
(
    SELECT
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID,
        oi.Category,

        COALESCE(SUM(oi.Gross_Merchandise_Value_INR), 0) AS GMV,
        COALESCE(SUM(oi.Commission_Amount_INR), 0) AS Commission_Revenue,
        COALESCE(SUM(oi.Platform_Funded_Discount_INR), 0) AS Platform_Discounts,
        COALESCE(SUM(oi.Payment_Processing_Cost_INR), 0) AS Processing_Cost,
        COALESCE(SUM(oi.Shipping_Subsidy_INR), 0) AS Shipping_Subsidy,
        COALESCE(SUM(r.Return_Logistics_Cost_INR), 0) AS Return_Logistics_Cost,
        COALESCE(SUM(r.Commission_Reversal_INR), 0) AS Commission_Reversals

    FROM Campaign_Assignments ca

    INNER JOIN Promotions p
        ON ca.Promotion_ID = p.Promotion_ID

    LEFT JOIN Orders o
        ON ca.Customer_ID = o.Customer_ID
        AND o.Order_Date BETWEEN p.Start_Date AND p.End_Date
        AND o.Order_Status = 'Delivered'

    LEFT JOIN Order_Items oi
        ON o.Order_ID = oi.Order_ID
        AND oi.Order_Item_Status = 'Fulfilled'

    LEFT JOIN Returns r
        ON oi.Order_Item_ID = r.Order_Item_ID

    GROUP BY
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID,
        oi.Category
),
Category_Group_Performance AS
(
    SELECT
        Category,
        Group_Type,

        COUNT(DISTINCT Customer_ID) AS Assigned_Customers,
        SUM(GMV) AS Total_GMV,
        SUM(Commission_Revenue) AS Commission_Revenue,
        SUM(Platform_Discounts) AS Platform_Discounts,
        SUM(Processing_Cost) AS Processing_Cost,
        SUM(Shipping_Subsidy) AS Shipping_Subsidy,
        SUM(Return_Logistics_Cost) AS Return_Logistics_Cost,
        SUM(Commission_Reversals) AS Commission_Reversals,

        SUM(
            Commission_Revenue
            - Platform_Discounts
            - Processing_Cost
            - Shipping_Subsidy
            - Return_Logistics_Cost
            - Commission_Reversals
        ) AS Operating_Contribution

    FROM Customer_Category_Performance
    WHERE Category IS NOT NULL
    GROUP BY Category, Group_Type
)
SELECT
    Category,
    Group_Type,
    Assigned_Customers,
    Total_GMV,
    Commission_Revenue,
    Platform_Discounts,
    Operating_Contribution,

    CAST(
        Operating_Contribution * 1.0 / NULLIF(Assigned_Customers, 0)
        AS DECIMAL(18,2)
    ) AS Contribution_Per_Assigned_Customer

FROM Category_Group_Performance
ORDER BY Category, Group_Type;


-- Seller-level profitability analysis --


WITH Seller_Performance AS
(
    SELECT
        oi.Seller_ID,

        COUNT(DISTINCT oi.Order_ID) AS Total_Orders,
        COUNT(oi.Order_Item_ID) AS Total_Items,

        SUM(oi.Gross_Merchandise_Value_INR) AS Total_GMV,
        SUM(oi.Commission_Amount_INR) AS Commission_Revenue,
        SUM(oi.Platform_Funded_Discount_INR) AS Platform_Discounts,
        SUM(oi.Payment_Processing_Cost_INR) AS Processing_Cost,
        SUM(oi.Shipping_Subsidy_INR) AS Shipping_Subsidy,

        COALESCE(SUM(r.Return_Logistics_Cost_INR), 0)
            AS Return_Logistics_Cost,

        COALESCE(SUM(r.Commission_Reversal_INR), 0)
            AS Commission_Reversals

    FROM Order_Items oi

    INNER JOIN Orders o
        ON oi.Order_ID = o.Order_ID

    LEFT JOIN Returns r
        ON oi.Order_Item_ID = r.Order_Item_ID

    WHERE
        o.Order_Status = 'Delivered'
        AND oi.Order_Item_Status = 'Fulfilled'

    GROUP BY oi.Seller_ID
)
SELECT
    Seller_ID,
    Total_Orders,
    Total_Items,
    Total_GMV,
    Commission_Revenue,
    Platform_Discounts,
    Processing_Cost,
    Shipping_Subsidy,
    Return_Logistics_Cost,
    Commission_Reversals,

    Commission_Revenue
        - Platform_Discounts
        - Processing_Cost
        - Shipping_Subsidy
        - Return_Logistics_Cost
        - Commission_Reversals AS Operating_Contribution,

    CAST(
        (
            Commission_Revenue
            - Platform_Discounts
            - Processing_Cost
            - Shipping_Subsidy
            - Return_Logistics_Cost
            - Commission_Reversals
        ) * 100.0 / NULLIF(Total_GMV, 0)
        AS DECIMAL(10,2)
    ) AS Contribution_Margin_Percentage

FROM Seller_Performance
ORDER BY Operating_Contribution DESC;



-- Why are 117 sellers generating negative operating contribution --

WITH Return_Costs AS
(
    SELECT
        Order_Item_ID,
        SUM(Return_Logistics_Cost_INR) AS Return_Logistics_Cost,
        SUM(Commission_Reversal_INR) AS Commission_Reversals
    FROM Returns
    GROUP BY Order_Item_ID
),
Seller_Performance AS
(
    SELECT
        oi.Seller_ID,
        COUNT(DISTINCT oi.Order_ID) AS Total_Orders,
        COUNT(*) AS Total_Items,
        SUM(oi.Gross_Merchandise_Value_INR) AS Total_GMV,
        SUM(oi.Commission_Amount_INR) AS Commission_Revenue,
        SUM(oi.Platform_Funded_Discount_INR) AS Platform_Discounts,
        SUM(oi.Payment_Processing_Cost_INR) AS Processing_Cost,
        SUM(oi.Shipping_Subsidy_INR) AS Shipping_Subsidy,
        SUM(COALESCE(rc.Return_Logistics_Cost, 0)) AS Return_Logistics_Cost,
        SUM(COALESCE(rc.Commission_Reversals, 0)) AS Commission_Reversals
    FROM Order_Items oi
    LEFT JOIN Return_Costs rc
        ON oi.Order_Item_ID = rc.Order_Item_ID
    WHERE oi.Order_Item_Status = 'Fulfilled'
    GROUP BY oi.Seller_ID
),
Final_Performance AS
(
    SELECT *,
        Commission_Revenue
        - Platform_Discounts
        - Processing_Cost
        - Shipping_Subsidy
        - Return_Logistics_Cost
        - Commission_Reversals AS Operating_Contribution
    FROM Seller_Performance
)
SELECT
    Seller_ID,
    Total_Orders,
    Total_Items,
    Total_GMV,
    Commission_Revenue,
    Platform_Discounts,
    Processing_Cost,
    Shipping_Subsidy,
    Return_Logistics_Cost,
    Commission_Reversals,
    Operating_Contribution
FROM Final_Performance
WHERE Operating_Contribution < 0
ORDER BY Operating_Contribution ASC;



-- Identify the main cost drivers --

WITH Return_Costs AS
(
    SELECT
        Order_Item_ID,
        SUM(Return_Logistics_Cost_INR) AS Return_Logistics_Cost,
        SUM(Commission_Reversal_INR) AS Commission_Reversals
    FROM Returns
    GROUP BY Order_Item_ID
),
Seller_Performance AS
(
    SELECT
        oi.Seller_ID,
        SUM(oi.Commission_Amount_INR) AS Commission_Revenue,
        SUM(oi.Platform_Funded_Discount_INR) AS Platform_Discounts,
        SUM(oi.Payment_Processing_Cost_INR) AS Processing_Cost,
        SUM(oi.Shipping_Subsidy_INR) AS Shipping_Subsidy,
        SUM(COALESCE(rc.Return_Logistics_Cost, 0)) AS Return_Logistics_Cost,
        SUM(COALESCE(rc.Commission_Reversals, 0)) AS Commission_Reversals
    FROM Order_Items oi
    LEFT JOIN Return_Costs rc
        ON oi.Order_Item_ID = rc.Order_Item_ID
    WHERE oi.Order_Item_Status = 'Fulfilled'
    GROUP BY oi.Seller_ID
),
Loss_Making_Sellers AS
(
    SELECT *,
        Commission_Revenue
        - Platform_Discounts
        - Processing_Cost
        - Shipping_Subsidy
        - Return_Logistics_Cost
        - Commission_Reversals AS Operating_Contribution
    FROM Seller_Performance
)
SELECT
    COUNT(*) AS Loss_Making_Sellers,
    SUM(Commission_Revenue) AS Total_Commission_Revenue,
    SUM(Platform_Discounts) AS Total_Platform_Discounts,
    SUM(Processing_Cost) AS Total_Processing_Cost,
    SUM(Shipping_Subsidy) AS Total_Shipping_Subsidy,
    SUM(Return_Logistics_Cost) AS Total_Return_Logistics_Cost,
    SUM(Commission_Reversals) AS Total_Commission_Reversals,
    SUM(Operating_Contribution) AS Total_Operating_Contribution
FROM Loss_Making_Sellers
WHERE Operating_Contribution < 0;


-- compare seller return rates --

WITH Seller_Items AS
(
    SELECT
        Seller_ID,
        COUNT(*) AS Total_Fulfilled_Items
    FROM Order_Items
    WHERE Order_Item_Status = 'Fulfilled'
    GROUP BY Seller_ID
),
Seller_Returns AS
(
    SELECT
        oi.Seller_ID,
        COUNT(DISTINCT r.Order_Item_ID) AS Returned_Items,
        SUM(r.Return_Logistics_Cost_INR) AS Return_Logistics_Cost,
        SUM(r.Commission_Reversal_INR) AS Commission_Reversals
    FROM Order_Items oi
    INNER JOIN Returns r
        ON oi.Order_Item_ID = r.Order_Item_ID
    WHERE oi.Order_Item_Status = 'Fulfilled'
    GROUP BY oi.Seller_ID
)
SELECT
    si.Seller_ID,
    si.Total_Fulfilled_Items,
    COALESCE(sr.Returned_Items, 0) AS Returned_Items,
    CAST(
        COALESCE(sr.Returned_Items, 0) * 100.0
        / NULLIF(si.Total_Fulfilled_Items, 0)
        AS DECIMAL(10,2)
    ) AS Return_Rate_Percentage,
    COALESCE(sr.Return_Logistics_Cost, 0) AS Return_Logistics_Cost,
    COALESCE(sr.Commission_Reversals, 0) AS Commission_Reversals
FROM Seller_Items si
LEFT JOIN Seller_Returns sr
    ON si.Seller_ID = sr.Seller_ID
ORDER BY Return_Rate_Percentage DESC;



-- Profitable vs loss-making sellers --

WITH Return_Costs AS
(
    SELECT
        Order_Item_ID,
        SUM(Return_Logistics_Cost_INR) AS Return_Logistics_Cost,
        SUM(Commission_Reversal_INR) AS Commission_Reversals
    FROM Returns
    GROUP BY Order_Item_ID
),
Seller_Performance AS
(
    SELECT
        oi.Seller_ID,
        COUNT(*) AS Fulfilled_Items,
        SUM(oi.Commission_Amount_INR) AS Commission_Revenue,
        SUM(oi.Platform_Funded_Discount_INR) AS Platform_Discounts,
        SUM(oi.Payment_Processing_Cost_INR) AS Processing_Cost,
        SUM(oi.Shipping_Subsidy_INR) AS Shipping_Subsidy,
        SUM(CASE WHEN rc.Order_Item_ID IS NOT NULL
            THEN 1 ELSE 0 END) AS Returned_Items,
        SUM(COALESCE(rc.Return_Logistics_Cost, 0))
            AS Return_Logistics_Cost,
        SUM(COALESCE(rc.Commission_Reversals, 0))
            AS Commission_Reversals
    FROM Order_Items oi
    LEFT JOIN Return_Costs rc
        ON oi.Order_Item_ID = rc.Order_Item_ID
    WHERE oi.Order_Item_Status = 'Fulfilled'
    GROUP BY oi.Seller_ID
),
Seller_Results AS
(
    SELECT *,
        Commission_Revenue
        - Platform_Discounts
        - Processing_Cost
        - Shipping_Subsidy
        - Return_Logistics_Cost
        - Commission_Reversals AS Operating_Contribution
    FROM Seller_Performance
)
SELECT
    CASE
        WHEN Operating_Contribution >= 0
            THEN 'Profitable'
        ELSE 'Loss-Making'
    END AS Seller_Status,

    COUNT(*) AS Total_Sellers,

    AVG(Returned_Items * 100.0 /
        NULLIF(Fulfilled_Items, 0)) AS Average_Return_Rate,

    AVG(Shipping_Subsidy * 1.0 /
        NULLIF(Fulfilled_Items, 0)) AS Shipping_Cost_Per_Item,

    AVG(Return_Logistics_Cost * 1.0 /
        NULLIF(Fulfilled_Items, 0)) AS Return_Cost_Per_Item,

    SUM(Operating_Contribution) AS Total_Operating_Contribution

FROM Seller_Results
GROUP BY
    CASE
        WHEN Operating_Contribution >= 0
            THEN 'Profitable'
        ELSE 'Loss-Making'
    END;


-- Promotion category analysis.
WITH Customer_Performance AS
(
    SELECT
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID,

        COUNT(DISTINCT o.Order_ID) AS Total_Orders,

        SUM(oi.Commission_Amount_INR) AS Commission_Revenue,
        SUM(oi.Platform_Funded_Discount_INR) AS Platform_Discounts,
        SUM(oi.Payment_Processing_Cost_INR) AS Processing_Cost,
        SUM(oi.Shipping_Subsidy_INR) AS Shipping_Subsidy,
        SUM(COALESCE(r.Return_Logistics_Cost_INR, 0))
            AS Return_Logistics_Cost,
        SUM(COALESCE(r.Commission_Reversal_INR, 0))
            AS Commission_Reversals

    FROM Campaign_Assignments ca

    INNER JOIN Promotions p
        ON ca.Promotion_ID = p.Promotion_ID

    LEFT JOIN Orders o
        ON ca.Customer_ID = o.Customer_ID
       AND o.Order_Date BETWEEN p.Start_Date AND p.End_Date
       AND o.Order_Date >= ca.Assignment_Date

    LEFT JOIN Order_Items oi
        ON o.Order_ID = oi.Order_ID
       AND oi.Order_Item_Status = 'Fulfilled'

    LEFT JOIN Returns r
        ON oi.Order_Item_ID = r.Order_Item_ID

    GROUP BY
        ca.Promotion_ID,
        ca.Group_Type,
        ca.Customer_ID
),

Campaign_Performance AS
(
    SELECT
        Promotion_ID,
        Group_Type,
        COUNT(*) AS Assigned_Customers,

        SUM(
            COALESCE(Commission_Revenue, 0)
            - COALESCE(Platform_Discounts, 0)
            - COALESCE(Processing_Cost, 0)
            - COALESCE(Shipping_Subsidy, 0)
            - COALESCE(Return_Logistics_Cost, 0)
            - COALESCE(Commission_Reversals, 0)
        ) AS Total_Operating_Contribution,

        AVG(
            COALESCE(Commission_Revenue, 0)
            - COALESCE(Platform_Discounts, 0)
            - COALESCE(Processing_Cost, 0)
            - COALESCE(Shipping_Subsidy, 0)
            - COALESCE(Return_Logistics_Cost, 0)
            - COALESCE(Commission_Reversals, 0)
        ) AS Avg_Contribution_Per_Customer

    FROM Customer_Performance
    GROUP BY
        Promotion_ID,
        Group_Type
)

SELECT
    p.Promotion_Type,
    cp.Group_Type,
    COUNT(*) AS Promotion_Count,
    SUM(cp.Assigned_Customers) AS Assigned_Customers,
    SUM(cp.Total_Operating_Contribution)
        AS Total_Operating_Contribution,
    AVG(cp.Avg_Contribution_Per_Customer)
        AS Avg_Contribution_Per_Customer

FROM Campaign_Performance cp

INNER JOIN Promotions p
    ON cp.Promotion_ID = p.Promotion_ID

GROUP BY
    p.Promotion_Type,
    cp.Group_Type

ORDER BY
    p.Promotion_Type,
    cp.Group_Type;


    -- product category profitability --

WITH Return_Costs AS
(
    SELECT
        Order_Item_ID,
        SUM(Return_Logistics_Cost_INR) AS Return_Logistics_Cost,
        SUM(Commission_Reversal_INR) AS Commission_Reversals
    FROM Returns
    GROUP BY Order_Item_ID
)
SELECT
    p.Category,
    COUNT(DISTINCT oi.Order_Item_ID) AS Total_Items,
    SUM(oi.Gross_Merchandise_Value_INR) AS Total_GMV,
    SUM(oi.Commission_Amount_INR) AS Commission_Revenue,
    SUM(oi.Platform_Funded_Discount_INR) AS Platform_Discounts,
    SUM(oi.Payment_Processing_Cost_INR) AS Processing_Cost,
    SUM(oi.Shipping_Subsidy_INR) AS Shipping_Subsidy,
    SUM(COALESCE(rc.Return_Logistics_Cost, 0))
        AS Return_Logistics_Cost,
    SUM(COALESCE(rc.Commission_Reversals, 0))
        AS Commission_Reversals
FROM Order_Items oi
INNER JOIN Products p
    ON oi.Product_ID = p.Product_ID
LEFT JOIN Return_Costs rc
    ON oi.Order_Item_ID = rc.Order_Item_ID
WHERE oi.Order_Item_Status = 'Fulfilled'
GROUP BY
    p.Category
ORDER BY
    Total_GMV DESC;


    -- Category return-rate analysis --

WITH Category_Items AS
(
    SELECT
        p.Category,
        oi.Order_Item_ID
    FROM Order_Items oi
    INNER JOIN Products p
        ON oi.Product_ID = p.Product_ID
    WHERE oi.Order_Item_Status = 'Fulfilled'
),
Category_Returns AS
(
    SELECT DISTINCT
        ci.Category,
        ci.Order_Item_ID
    FROM Category_Items ci
    INNER JOIN Returns r
        ON ci.Order_Item_ID = r.Order_Item_ID
)
SELECT
    ci.Category,
    COUNT(DISTINCT ci.Order_Item_ID) AS Total_Items,
    COUNT(DISTINCT cr.Order_Item_ID) AS Returned_Items,
    CAST(
        COUNT(DISTINCT cr.Order_Item_ID) * 100.0
        / NULLIF(COUNT(DISTINCT ci.Order_Item_ID), 0)
        AS DECIMAL(10,2)
    ) AS Return_Rate_Percentage
FROM Category_Items ci
LEFT JOIN Category_Returns cr
    ON ci.Category = cr.Category
   AND ci.Order_Item_ID = cr.Order_Item_ID
GROUP BY
    ci.Category
ORDER BY
    Return_Rate_Percentage DESC;

-- Discount spending by promotion type and funding source --

SELECT
    p.Promotion_Type,
    pu.Funding_Type,
    COUNT(DISTINCT pu.Usage_ID) AS Total_Promotion_Uses,
    COUNT(DISTINCT pu.Order_ID) AS Total_Orders,
    SUM(pu.Discount_Applied_INR) AS Total_Discount_INR,
    AVG(pu.Discount_Applied_INR) AS Average_Discount_INR
FROM Promotion_Usage pu
INNER JOIN Promotions p
    ON pu.Promotion_ID = p.Promotion_ID
GROUP BY
    p.Promotion_Type,
    pu.Funding_Type
ORDER BY
    p.Promotion_Type,
    Total_Discount_INR DESC;



    -- Discount reconciliation --

    SELECT
    COUNT(DISTINCT pu.Order_Item_ID) AS Promotion_Usage_Items,

    SUM(pu.Discount_Applied_INR)
        AS Promotion_Usage_Discount,

    SUM(oi.Platform_Funded_Discount_INR)
        AS Order_Items_Platform_Discount,

    SUM(oi.Seller_Funded_Discount_INR)
        AS Order_Items_Seller_Discount,

    SUM(oi.Platform_Funded_Discount_INR
        + oi.Seller_Funded_Discount_INR)
        AS Order_Items_Total_Discount

FROM Promotion_Usage pu
INNER JOIN Order_Items oi
    ON pu.Order_Item_ID = oi.Order_Item_ID;



    -- Identify the exact mismatched order items --

    WITH Usage_Discounts AS
(
    SELECT
        Order_Item_ID,
        SUM(Discount_Applied_INR) AS Usage_Discount
    FROM Promotion_Usage
    GROUP BY Order_Item_ID
)
SELECT
    oi.Order_Item_ID,
    ud.Usage_Discount,
    oi.Platform_Funded_Discount_INR,
    oi.Seller_Funded_Discount_INR,
    (
        oi.Platform_Funded_Discount_INR
        + oi.Seller_Funded_Discount_INR
    ) AS Order_Items_Total_Discount,
    ud.Usage_Discount
    - (
        oi.Platform_Funded_Discount_INR
        + oi.Seller_Funded_Discount_INR
    ) AS Difference
FROM Usage_Discounts ud
INNER JOIN Order_Items oi
    ON ud.Order_Item_ID = oi.Order_Item_ID
WHERE ABS(
    ud.Usage_Discount
    - (
        oi.Platform_Funded_Discount_INR
        + oi.Seller_Funded_Discount_INR
    )
) > 0.01
ORDER BY ABS(
    ud.Usage_Discount
    - (
        oi.Platform_Funded_Discount_INR
        + oi.Seller_Funded_Discount_INR
    )
) DESC;
  



  SELECT
    Order_Item_ID,
    COUNT(*) AS Usage_Records
FROM Promotion_Usage
GROUP BY Order_Item_ID
HAVING COUNT(*) > 1
ORDER BY Usage_Records DESC;




WITH Usage_Discounts AS
(
    SELECT
        Order_Item_ID,
        SUM(Discount_Applied_INR) AS Usage_Discount
    FROM Promotion_Usage
    GROUP BY Order_Item_ID
),
Item_Discounts AS
(
    SELECT
        Order_Item_ID,
        SUM(
            Platform_Funded_Discount_INR
            + Seller_Funded_Discount_INR
        ) AS Item_Discount
    FROM Order_Items
    GROUP BY Order_Item_ID
)
SELECT
    SUM(ud.Usage_Discount) AS Promotion_Usage_Discount,
    SUM(id.Item_Discount) AS Order_Items_Discount,
    SUM(ud.Usage_Discount - id.Item_Discount) AS Difference
FROM Usage_Discounts ud
INNER JOIN Item_Discounts id
    ON ud.Order_Item_ID = id.Order_Item_ID;