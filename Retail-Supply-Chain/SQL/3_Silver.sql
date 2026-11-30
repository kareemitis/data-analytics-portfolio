-- View Data [Customer]
SELECT * FROM Silver.Customer;

-- ___________________________________________________________

SELECT
    TRY_CAST(TRIM([Customer Id]) AS INT)                             AS customer_id,
    TRIM([Customer Fname])                                           AS first_name,
    TRIM([Customer Lname])                                           AS last_name,
    TRIM(
        COALESCE(NULLIF(TRIM([Customer Fname]), ''), '') + ' ' +
        COALESCE(NULLIF(TRIM([Customer Lname]), ''), '')
    )                                                                AS full_name,
    TRIM([Customer Segment])                                         AS customer_segment,
    TRIM([Customer City])                                            AS customer_city,
    UPPER(TRIM([Customer State]))                                    AS customer_state,
    TRIM([Customer Street])                                          AS customer_street,
    CASE
        WHEN NULLIF(TRIM([Customer Zipcode]), '') IS NULL THEN NULL
        WHEN TRIM([Customer Zipcode]) LIKE '%.0'
            THEN LEFT(TRIM([Customer Zipcode]), LEN(TRIM([Customer Zipcode])) - 2)
        ELSE TRIM([Customer Zipcode])
    END                                                              AS customer_zipcode,
    TRIM([Customer Country])                                         AS customer_country,
    CONCAT_WS(
        ', ',
        NULLIF(TRIM([Customer Street]), ''),
        NULLIF(TRIM([Customer City]), ''),
        NULLIF(UPPER(TRIM([Customer State])), ''),
        CASE
            WHEN NULLIF(TRIM([Customer Zipcode]), '') IS NULL THEN NULL
            WHEN TRIM([Customer Zipcode]) LIKE '%.0'
                THEN LEFT(TRIM([Customer Zipcode]), LEN(TRIM([Customer Zipcode])) - 2)
            ELSE TRIM([Customer Zipcode])
        END,
        NULLIF(TRIM([Customer Country]), '')
    )                                                                AS customer_full_address,
    TRY_CAST(TRIM([Latitude]) AS DECIMAL(12, 6))                     AS latitude,
    TRY_CAST(TRIM([Longitude]) AS DECIMAL(12, 6))                    AS longitude,
    TRY_CAST(TRIM([Customer Birth Date]) AS DATE)                    AS birth_date,
    CASE
        WHEN TRY_CAST(TRIM([Customer Birth Date]) AS DATE) IS NULL THEN NULL
        ELSE DATEDIFF(YEAR, TRY_CAST(TRIM([Customer Birth Date]) AS DATE), CAST(GETDATE() AS DATE))
    END                                                              AS age
INTO Silver.Customer
FROM Bronze.Customer
WHERE TRY_CAST(TRIM([Customer Id]) AS INT) IS NOT NULL;

-- ___________________________________________________________
-- PK [Customer]

ALTER TABLE Silver.Customer
ALTER COLUMN customer_id INT NOT NULL;

ALTER TABLE Silver.Customer
ADD CONSTRAINT PK_Silver_Customer PRIMARY KEY (customer_id);



-- ___________________________________________________________




-- View Data [Product]

SELECT * FROM Silver.Product;
-- ___________________________________________________________

SELECT
    TRY_CAST(TRIM([Product Card Id]) AS INT)                        AS product_card_id,
    TRIM([Product Name])                                             AS product_name,
    TRY_CAST(TRIM([Product Price]) AS DECIMAL(18, 4))                AS product_price,
    CASE
        WHEN TRY_CAST(TRIM([Product Price]) AS DECIMAL(18, 4)) < 50   THEN 'Low'
        WHEN TRY_CAST(TRIM([Product Price]) AS DECIMAL(18, 4)) < 250  THEN 'Medium'
        ELSE 'High'
    END                                                              AS price_tier,
    TRY_CAST(TRIM([Product Status]) AS INT)                          AS product_status,
    TRY_CAST(TRIM([Category Id]) AS INT)                             AS category_id,
    TRIM([Category Name])                                            AS category_name,
    TRY_CAST(TRIM([Department Id]) AS INT)                           AS department_id,
    TRIM([Department Name])                                          AS department_name
INTO Silver.Product
FROM Bronze.[Product]
WHERE TRY_CAST(TRIM([Product Card Id]) AS INT) IS NOT NULL;

-- ___________________________________________________________
-- PK [Product]

ALTER TABLE Silver.Product
ALTER COLUMN product_card_id INT NOT NULL;

ALTER TABLE Silver.Product
ADD CONSTRAINT PK_Silver_Product PRIMARY KEY (product_card_id);



-- ___________________________________________________________


-- View Data [Salesman]


SELECT * FROM Silver.Salesman;
-- ___________________________________________________________


SELECT
    TRY_CAST(TRIM([Salesman Id]) AS INT)                             AS salesman_id,
    TRIM([Salesman Fname])                                           AS first_name,
    TRIM([Salesman Lname])                                           AS last_name,
    TRIM(
        COALESCE(NULLIF(TRIM([Salesman Fname]), ''), '') + ' ' +
        COALESCE(NULLIF(TRIM([Salesman Lname]), ''), '')
    )                                                                AS salesman_full_name,
    CASE
        WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('latam', 'latin america') THEN 'LATAM'
        WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('eu', 'europe') THEN 'Europe'
        WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('apac', 'asia-pacific', 'pacific asia') THEN 'Pacific Asia'
        WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('usca', 'u.s.-canada', 'us and canada', 'us & canada') THEN 'USCA'
        WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('afr', 'africa') THEN 'Africa'
        ELSE TRIM([Market])
    END                                                              AS market,
    CASE
        WHEN LOWER(REPLACE(TRIM([Region]), '  ', ' ')) = 'south of usa' THEN 'South of USA'
        WHEN LOWER(REPLACE(TRIM([Region]), '  ', ' ')) = 'us center'    THEN 'US Center'
        WHEN LOWER(REPLACE(TRIM([Region]), '  ', ' ')) = 'west of usa'  THEN 'West of USA'
        WHEN LOWER(REPLACE(TRIM([Region]), '  ', ' ')) = 'east of usa'  THEN 'East of USA'
        ELSE REPLACE(TRIM([Region]), '  ', ' ')
    END                                                              AS region,
    TRY_CAST(TRIM([Hire Date]) AS DATE)                              AS hire_date,
    TRY_CAST(TRIM([Commission Rate]) AS DECIMAL(10, 6))              AS commission_rate
INTO Silver.Salesman
FROM Bronze.Salesman
WHERE TRY_CAST(TRIM([Salesman Id]) AS INT) IS NOT NULL;

-- ___________________________________________________________
-- PK [Salesman]

ALTER TABLE Silver.Salesman
ALTER COLUMN salesman_id INT NOT NULL;

ALTER TABLE Silver.Salesman
ADD CONSTRAINT PK_Silver_Salesman PRIMARY KEY (salesman_id);







-- ___________________________________________________________


-- View Data [Orders]

SELECT * FROM Silver.Orders;

-- ___________________________________________________________


WITH CleanOrders AS (
    SELECT
        TRY_CAST(TRIM([Order Item Id]) AS BIGINT)                     AS order_item_id,
        TRY_CAST(TRIM([Order Id]) AS BIGINT)                          AS order_id,
        TRY_CAST(TRIM([Customer Id]) AS INT)                          AS customer_id,
        TRY_CAST(TRIM([Product Card Id]) AS INT)                      AS product_card_id,
        TRY_CAST(TRIM([salesman_id]) AS INT)                          AS salesman_id,
        UPPER(TRIM([Type]))                                          AS order_type,
        TRY_CAST(TRIM([Days for shipping (real)]) AS INT)              AS days_for_shipping_real,
        TRY_CAST(TRIM([Days for shipment (scheduled)]) AS INT)         AS days_for_shipment_sched,
        CASE
            WHEN LOWER(REPLACE(TRIM([Delivery Status]), '  ', ' ')) = 'late delivery'    THEN 'Late delivery'
            WHEN LOWER(REPLACE(TRIM([Delivery Status]), '  ', ' ')) = 'advance shipping' THEN 'Advance shipping'
            WHEN LOWER(REPLACE(TRIM([Delivery Status]), '  ', ' ')) = 'shipping on time' THEN 'Shipping on time'
            WHEN LOWER(REPLACE(TRIM([Delivery Status]), '  ', ' ')) = 'shipping canceled'THEN 'Shipping canceled'
            ELSE TRIM([Delivery Status])
        END                                                          AS delivery_status,
        TRY_CAST(TRIM([Late_delivery_risk]) AS BIT)                  AS late_delivery_risk,
        CASE
            WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('latam', 'latin america') THEN 'LATAM'
            WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('eu', 'europe') THEN 'Europe'
            WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('apac', 'asia-pacific', 'pacific asia') THEN 'Pacific Asia'
            WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('usca', 'u.s.-canada', 'us and canada', 'us & canada') THEN 'USCA'
            WHEN LOWER(REPLACE(TRIM([Market]), '  ', ' ')) IN ('afr', 'africa') THEN 'Africa'
            ELSE TRIM([Market])
        END                                                          AS market,
        CASE
            WHEN LOWER(REPLACE(TRIM([Order Region]), '  ', ' ')) = 'south of usa' THEN 'South of USA'
            WHEN LOWER(REPLACE(TRIM([Order Region]), '  ', ' ')) = 'us center'    THEN 'US Center'
            WHEN LOWER(REPLACE(TRIM([Order Region]), '  ', ' ')) = 'west of usa'  THEN 'West of USA'
            WHEN LOWER(REPLACE(TRIM([Order Region]), '  ', ' ')) = 'east of usa'  THEN 'East of USA'
            ELSE REPLACE(TRIM([Order Region]), '  ', ' ')
        END                                                          AS order_region,
        TRIM([Order State])                                          AS order_state,
        UPPER(TRIM([Order Status]))                                  AS order_status,
        NULLIF(TRIM([Order Zipcode]), '')                            AS order_zipcode,
        TRY_CAST(TRIM([order date (DateOrders)]) AS DATETIME2)         AS order_datetime,
        TRY_CAST(TRIM([shipping date (DateOrders)]) AS DATETIME2)      AS shipping_datetime,
        CASE
            WHEN LOWER(REPLACE(TRIM([Shipping Mode]), '  ', ' ')) IN ('standard class', 'std class', 'standard') THEN 'Standard Class'
            WHEN LOWER(REPLACE(TRIM([Shipping Mode]), '  ', ' ')) IN ('second class', '2nd class') THEN 'Second Class'
            WHEN LOWER(REPLACE(TRIM([Shipping Mode]), '  ', ' ')) IN ('first class', '1st class') THEN 'First Class'
            WHEN LOWER(REPLACE(TRIM([Shipping Mode]), '  ', ' ')) IN ('same day', 'same-day') THEN 'Same Day'
            ELSE TRIM([Shipping Mode])
        END                                                          AS shipping_mode,
        TRY_CAST(TRIM([Order Item Quantity]) AS INT)                 AS order_item_quantity,
        TRY_CAST(TRIM([Order Item Discount]) AS DECIMAL(18, 4))         AS order_item_discount,
        TRY_CAST(TRIM([Order Item Total]) AS DECIMAL(18, 4))            AS order_item_total,
        TRY_CAST(TRIM([Benefit per order]) AS DECIMAL(18, 4))           AS benefit_per_order,
        TRY_CAST(TRIM([Order Item Profit Ratio]) AS DECIMAL(10, 4))   AS order_item_profit_ratio
    FROM Bronze.Orders
    WHERE TRY_CAST(TRIM([Order Item Id]) AS BIGINT) IS NOT NULL
)
SELECT
    order_item_id,
    order_id,
    customer_id,
    product_card_id,
    salesman_id,
    order_type,
    days_for_shipping_real,
    days_for_shipment_sched,
    (days_for_shipping_real - days_for_shipment_sched)               AS shipping_delay_days,
    delivery_status,
    CAST(CASE
        WHEN delivery_status = 'Late delivery' OR late_delivery_risk = 1 THEN 1
        ELSE 0
    END AS BIT)                                                      AS is_late_delivery,
    late_delivery_risk,
    market,
    order_region,
    order_state,
    order_status,
    order_zipcode,
    order_datetime,
    shipping_datetime,
    YEAR(order_datetime)                                             AS order_year,
    MONTH(order_datetime)                                            AS order_month,
    shipping_mode,
    order_item_quantity,
    CASE
        WHEN order_item_quantity > 0
            THEN CAST(order_item_total / order_item_quantity AS DECIMAL(18, 4))
        ELSE CAST(0 AS DECIMAL(18, 4))
    END                                                              AS unit_price,
    order_item_discount,
    order_item_total,
    CAST(order_item_quantity * (
        CASE
            WHEN order_item_quantity > 0
                THEN order_item_total / order_item_quantity
            ELSE CAST(0 AS DECIMAL(18, 4))
        END
    ) AS DECIMAL(18, 4))                                             AS line_item_revenue,
    benefit_per_order,
    order_item_profit_ratio
INTO Silver.Orders
FROM CleanOrders;


-- ___________________________________________________________
-- PK [Orders]

ALTER TABLE Silver.Orders
ALTER COLUMN order_item_id BIGINT NOT NULL;

ALTER TABLE Silver.Orders
ADD CONSTRAINT PK_Silver_Orders PRIMARY KEY (order_item_id);

-- =======================================================================

SELECT
    'Customer' AS table_name,
    (SELECT COUNT(*) FROM Bronze.Customer) AS bronze_count,
    (SELECT COUNT(*) FROM Silver.Customer) AS silver_count,
    (SELECT COUNT(*) FROM Bronze.Customer) - (SELECT COUNT(*) FROM Silver.Customer) AS diff
UNION ALL
SELECT
    'Product',
    (SELECT COUNT(*) FROM Bronze.[Product]),
    (SELECT COUNT(*) FROM Silver.Product),
    (SELECT COUNT(*) FROM Bronze.[Product]) - (SELECT COUNT(*) FROM Silver.Product)
UNION ALL
SELECT
    'Salesman',
    (SELECT COUNT(*) FROM Bronze.Salesman),
    (SELECT COUNT(*) FROM Silver.Salesman),
    (SELECT COUNT(*) FROM Bronze.Salesman) - (SELECT COUNT(*) FROM Silver.Salesman)
UNION ALL
SELECT
    'Orders',
    (SELECT COUNT(*) FROM Bronze.Orders),
    (SELECT COUNT(*) FROM Silver.Orders),
    (SELECT COUNT(*) FROM Bronze.Orders) - (SELECT COUNT(*) FROM Silver.Orders);