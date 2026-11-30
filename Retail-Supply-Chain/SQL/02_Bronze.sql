-- View Data
SELECT * FROM Bronze.Customer;

-- ___________________________________________________________

                        -- Customer Table 

-- 1. Nulls & Blanks

SELECT
    SUM(CASE WHEN [Customer Id] IS NULL OR LTRIM(RTRIM([Customer Id])) = '' THEN 1 ELSE 0 END) AS BlankCustomerID,
    SUM(CASE WHEN [Customer Fname] IS NULL OR LTRIM(RTRIM([Customer Fname])) = '' THEN 1 ELSE 0 END) AS BlankFirstName,
    SUM(CASE WHEN [Customer Lname] IS NULL OR LTRIM(RTRIM([Customer Lname])) = '' THEN 1 ELSE 0 END) AS BlankLastName,
    SUM(CASE WHEN [Customer Segment] IS NULL OR LTRIM(RTRIM([Customer Segment])) = '' THEN 1 ELSE 0 END) AS BlankSegment,
    SUM(CASE WHEN [Customer City] IS NULL OR LTRIM(RTRIM([Customer City])) = '' THEN 1 ELSE 0 END) AS BlankCity,
    SUM(CASE WHEN [Customer State] IS NULL OR LTRIM(RTRIM([Customer State])) = '' THEN 1 ELSE 0 END) AS BlankState,
    SUM(CASE WHEN [Customer Country] IS NULL OR LTRIM(RTRIM([Customer Country])) = '' THEN 1 ELSE 0 END) AS BlankCountry,
    SUM(CASE WHEN [Customer Zipcode] IS NULL OR LTRIM(RTRIM([Customer Zipcode])) = '' THEN 1 ELSE 0 END) AS BlankZipcode,
    SUM(CASE WHEN [Customer Birth Date] IS NULL OR LTRIM(RTRIM([Customer Birth Date])) = '' THEN 1 ELSE 0 END) AS BlankBirthDate
FROM Bronze.Customer;

-- =============================================================

-- 2. Values that fail conversion

SELECT
    [Customer Id],
    [Customer Birth Date],
    [Latitude],
    [Longitude]
FROM Bronze.Customer
WHERE TRY_CAST([Customer Id] AS INT) IS NULL
   OR TRY_CAST([Customer Birth Date] AS DATE) IS NULL
   OR TRY_CAST([Latitude] AS DECIMAL(12, 6)) IS NULL
   OR TRY_CAST([Longitude] AS DECIMAL(12, 6)) IS NULL;

-- =============================================================

-- 3. Out of Range --> Birth Date

SELECT
    [Customer Id],
    [Customer Birth Date]
FROM Bronze.Customer
WHERE TRY_CAST([Customer Birth Date] AS DATE) > CAST(GETDATE() AS DATE)
   OR YEAR(TRY_CAST([Customer Birth Date] AS DATE)) < 1900;

-- =============================================================

-- 4. Inconsistent categorical values

SELECT
    [Customer Segment],
    COUNT(*) AS Cnt
FROM Bronze.Customer
GROUP BY [Customer Segment]
ORDER BY Cnt DESC;

-- ===========

SELECT
    [Customer Country],
    COUNT(*) AS Cnt
FROM Bronze.Customer
GROUP BY [Customer Country]
ORDER BY Cnt DESC;

-- ===========

SELECT
    [Customer State],
    COUNT(*) AS Cnt
FROM Bronze.Customer
GROUP BY [Customer State]
ORDER BY Cnt DESC;

-- =============================================================

-- 5. Duplicates IDs

SELECT
    [Customer Id],
    COUNT(*) AS CNT
FROM Bronze.Customer
GROUP BY [Customer Id]
HAVING COUNT(*) > 1;

-- =============================================================

-- 6. Total rows count

SELECT COUNT(*) AS TotalCustomer FROM Bronze.Customer;

-- =============================================================

-- 7. Orphan orders (Customers)

SELECT COUNT(*) AS OrphanCustomers
FROM Bronze.Orders AS o
LEFT JOIN Bronze.Customer AS c
    ON TRY_CAST(c.[Customer Id] AS INT) = TRY_CAST(o.[Customer Id] AS INT)
WHERE c.[Customer Id] IS NULL;

-- ============================================================================================================

                        -- Orders Table

-- View Data
SELECT * FROM Bronze.Orders;

-- =========================================

-- 1. Nulls & Blanks

SELECT
    SUM(CASE WHEN [Order Id] IS NULL OR LTRIM(RTRIM([Order Id])) = '' THEN 1 ELSE 0 END) AS BlankOrderID,
    SUM(CASE WHEN [Order Item Id] IS NULL OR LTRIM(RTRIM([Order Item Id])) = '' THEN 1 ELSE 0 END) AS BlankOrderItemID,
    SUM(CASE WHEN [Customer Id] IS NULL OR LTRIM(RTRIM([Customer Id])) = '' THEN 1 ELSE 0 END) AS BlankCustomerID,
    SUM(CASE WHEN [Product Card Id] IS NULL OR LTRIM(RTRIM([Product Card Id])) = '' THEN 1 ELSE 0 END) AS BlankProductID,
    SUM(CASE WHEN [salesman_id] IS NULL OR LTRIM(RTRIM([salesman_id])) = '' THEN 1 ELSE 0 END) AS BlankSalesmanID,
    SUM(CASE WHEN [Delivery Status] IS NULL OR LTRIM(RTRIM([Delivery Status])) = '' THEN 1 ELSE 0 END) AS BlankDeliveryStatus,
    SUM(CASE WHEN [Order Status] IS NULL OR LTRIM(RTRIM([Order Status])) = '' THEN 1 ELSE 0 END) AS BlankOrderStatus,
    SUM(CASE WHEN [Shipping Mode] IS NULL OR LTRIM(RTRIM([Shipping Mode])) = '' THEN 1 ELSE 0 END) AS BlankShippingMode,
    SUM(CASE WHEN [order date (DateOrders)] IS NULL OR LTRIM(RTRIM([order date (DateOrders)])) = '' THEN 1 ELSE 0 END) AS BlankOrderDate,
    SUM(CASE WHEN [Order Item Total] IS NULL OR LTRIM(RTRIM([Order Item Total])) = '' THEN 1 ELSE 0 END) AS BlankOrderItemTotal
FROM Bronze.Orders;

-- =========================================

-- 2. Values that fail conversion

SELECT
    [Order Item Id],
    [Order Id],
    [Customer Id],
    [Product Card Id],
    [salesman_id],
    [order date (DateOrders)],
    [shipping date (DateOrders)],
    [Order Item Quantity],
    [Order Item Total]
FROM Bronze.Orders
WHERE TRY_CAST([Order Item Id] AS BIGINT) IS NULL
   OR TRY_CAST([Order Id] AS BIGINT) IS NULL
   OR TRY_CAST([Customer Id] AS INT) IS NULL
   OR TRY_CAST([Product Card Id] AS INT) IS NULL
   OR TRY_CAST([salesman_id] AS INT) IS NULL
   OR TRY_CAST([order date (DateOrders)] AS DATETIME2) IS NULL
   OR TRY_CAST([shipping date (DateOrders)] AS DATETIME2) IS NULL
   OR TRY_CAST([Order Item Quantity] AS INT) IS NULL
   OR TRY_CAST([Order Item Total] AS DECIMAL(18, 4)) IS NULL;

-- =========================================

-- 3. Out of Range / Range Checks

SELECT
    [Order Item Id],
    [Order Id],
    [Order Item Quantity],
    [Order Item Total],
    [Days for shipping (real)],
    [Days for shipment (scheduled)],
    [order date (DateOrders)],
    [shipping date (DateOrders)]
FROM Bronze.Orders
WHERE TRY_CAST([Order Item Quantity] AS INT) <= 0
   OR TRY_CAST([Order Item Total] AS DECIMAL(18, 4)) < 0
   OR TRY_CAST([Days for shipping (real)] AS INT) < 0
   OR TRY_CAST([Days for shipment (scheduled)] AS INT) < 0
   OR TRY_CAST([shipping date (DateOrders)] AS DATETIME2) < TRY_CAST([order date (DateOrders)] AS DATETIME2);

-- =========================================

-- 4. Inconsistent categorical values

SELECT
    [Delivery Status],
    COUNT(*) AS Cnt
FROM Bronze.Orders
GROUP BY [Delivery Status]
ORDER BY Cnt DESC;

-- ==============

SELECT
    [Order Status],
    COUNT(*) AS Cnt
FROM Bronze.Orders
GROUP BY [Order Status]
ORDER BY Cnt DESC;

-- ==============

SELECT
    [Shipping Mode],
    COUNT(*) AS Cnt
FROM Bronze.Orders
GROUP BY [Shipping Mode]
ORDER BY Cnt DESC;

-- ==============

SELECT
    [Market],
    COUNT(*) AS Cnt
FROM Bronze.Orders
GROUP BY [Market]
ORDER BY Cnt DESC;

-- ==============

SELECT
    [Type],
    COUNT(*) AS Cnt
FROM Bronze.Orders
GROUP BY [Type]
ORDER BY Cnt DESC;

-- =========================================

-- 5. Duplicates IDs (True grain is Order Item Id; Order Id repeats)

SELECT
    [Order Item Id],
    COUNT(*) AS CNT
FROM Bronze.Orders
GROUP BY [Order Item Id]
HAVING COUNT(*) > 1;

-- =========================================

-- 6. Total rows count

SELECT COUNT(*) AS TotalOrders
FROM Bronze.Orders;

-- ============================================================================================================

                        -- Product Table

-- View Data

SELECT * FROM Bronze.[Product];

-- =========================================

-- 1. Nulls & Blanks

SELECT
    SUM(CASE WHEN [Product Card Id] IS NULL OR LTRIM(RTRIM([Product Card Id])) = '' THEN 1 ELSE 0 END) AS BlankProductID,
    SUM(CASE WHEN [Product Name] IS NULL OR LTRIM(RTRIM([Product Name])) = '' THEN 1 ELSE 0 END) AS BlankProductName,
    SUM(CASE WHEN [Product Price] IS NULL OR LTRIM(RTRIM([Product Price])) = '' THEN 1 ELSE 0 END) AS BlankProductPrice,
    SUM(CASE WHEN [Product Description] IS NULL OR LTRIM(RTRIM([Product Description])) = '' THEN 1 ELSE 0 END) AS BlankProductDescription,
    SUM(CASE WHEN [Category Name] IS NULL OR LTRIM(RTRIM([Category Name])) = '' THEN 1 ELSE 0 END) AS BlankCategoryName,
    SUM(CASE WHEN [Department Name] IS NULL OR LTRIM(RTRIM([Department Name])) = '' THEN 1 ELSE 0 END) AS BlankDepartmentName
FROM Bronze.Product;

-- =========================================

-- 2. Values that fail conversion

SELECT
    [Product Card Id],
    [Product Price],
    [Product Status],
    [Category Id],
    [Department Id]
FROM Bronze.Product
WHERE TRY_CAST([Product Card Id] AS INT) IS NULL
   OR TRY_CAST([Product Price] AS DECIMAL(18, 4)) IS NULL
   OR TRY_CAST([Product Status] AS INT) IS NULL
   OR TRY_CAST([Category Id] AS INT) IS NULL
   OR TRY_CAST([Department Id] AS INT) IS NULL;

-- =========================================

-- 3. Out of Range --> Product Price

SELECT
    [Product Card Id],
    [Product Name],
    [Product Price]
FROM Bronze.Product
WHERE TRY_CAST([Product Price] AS DECIMAL(18, 4)) <= 0;

-- =========================================

-- 4. Inconsistent categorical values

SELECT
    [Category Name],
    COUNT(*) AS Cnt
FROM Bronze.Product
GROUP BY [Category Name]
ORDER BY Cnt DESC;

-- ==================


SELECT
    [Department Name],
    COUNT(*) AS Cnt
FROM Bronze.Product
GROUP BY [Department Name]
ORDER BY Cnt DESC;

-- =========================================

-- 5. Duplicates IDs

SELECT
    [Product Card Id],
    COUNT(*) AS CNT
FROM Bronze.Product
GROUP BY [Product Card Id]
HAVING COUNT(*) > 1;

-- =========================================

-- 6. Total rows count

SELECT COUNT(*) AS TotalProducts
FROM Bronze.Product;

-- =========================================

-- 7. Orphan orders (Products)

SELECT COUNT(*) AS OrphanProducts
FROM Bronze.Orders AS o
LEFT JOIN Bronze.Product AS p
    ON TRY_CAST(p.[Product Card Id] AS INT) = TRY_CAST(o.[Product Card Id] AS INT)
WHERE p.[Product Card Id] IS NULL;

-- ============================================================================================================

                        -- Salesman Table

-- View Data
SELECT * FROM Bronze.Salesman;

-- =========================================

-- 1. Nulls & Blanks

SELECT
    SUM(CASE WHEN [Salesman Id] IS NULL OR LTRIM(RTRIM([Salesman Id])) = '' THEN 1 ELSE 0 END) AS BlankSalesmanID,
    SUM(CASE WHEN [Salesman Fname] IS NULL OR LTRIM(RTRIM([Salesman Fname])) = '' THEN 1 ELSE 0 END) AS BlankFirstName,
    SUM(CASE WHEN [Salesman Lname] IS NULL OR LTRIM(RTRIM([Salesman Lname])) = '' THEN 1 ELSE 0 END) AS BlankLastName,
    SUM(CASE WHEN [Market] IS NULL OR LTRIM(RTRIM([Market])) = '' THEN 1 ELSE 0 END) AS BlankMarket,
    SUM(CASE WHEN [Region] IS NULL OR LTRIM(RTRIM([Region])) = '' THEN 1 ELSE 0 END) AS BlankRegion,
    SUM(CASE WHEN [Hire Date] IS NULL OR LTRIM(RTRIM([Hire Date])) = '' THEN 1 ELSE 0 END) AS BlankHireDate,
    SUM(CASE WHEN [Commission Rate] IS NULL OR LTRIM(RTRIM([Commission Rate])) = '' THEN 1 ELSE 0 END) AS BlankCommissionRate
FROM Bronze.Salesman;

-- =========================================

-- 2. Values that fail conversion

SELECT
    [Salesman Id],
    [Hire Date],
    [Commission Rate]
FROM Bronze.Salesman
WHERE TRY_CAST([Salesman Id] AS INT) IS NULL
   OR TRY_CAST([Hire Date] AS DATE) IS NULL
   OR TRY_CAST([Commission Rate] AS DECIMAL(10, 6)) IS NULL;

-- =========================================

-- 3. Out of Range --> Hire Date & Commission Rate

SELECT
    [Salesman Id],
    [Hire Date],
    [Commission Rate]
FROM Bronze.Salesman
WHERE TRY_CAST([Hire Date] AS DATE) > CAST(GETDATE() AS DATE)
   OR YEAR(TRY_CAST([Hire Date] AS DATE)) < 2000
   OR TRY_CAST([Commission Rate] AS DECIMAL(10, 6)) < 0
   OR TRY_CAST([Commission Rate] AS DECIMAL(10, 6)) > 1;

-- =========================================

-- 4. Inconsistent categorical values

SELECT
    [Market],
    COUNT(*) AS Cnt
FROM Bronze.Salesman
GROUP BY [Market]
ORDER BY Cnt DESC;

-- =========================================

SELECT
    [Region],
    COUNT(*) AS Cnt
FROM Bronze.Salesman
GROUP BY [Region]
ORDER BY Cnt DESC;

-- =========================================

-- 5. Duplicates IDs

SELECT
    [Salesman Id],
    COUNT(*) AS CNT
FROM Bronze.Salesman
GROUP BY [Salesman Id]
HAVING COUNT(*) > 1;

-- =========================================

-- 6. Total rows count

SELECT COUNT(*) AS TotalSalesman
FROM Bronze.Salesman;

-- =========================================

-- 7. Orphan orders (Salesman)

SELECT COUNT(*) AS OrphanSalesmen
FROM BRONZE.Orders AS o
LEFT JOIN Bronze.Salesman AS s
    ON TRY_CAST(s.[Salesman Id] AS INT) = TRY_CAST(o.[salesman_id] AS INT)
WHERE s.[Salesman Id] IS NULL;