-- Earliest and latest Order / Shipping Date

SELECT
    MIN(CAST(order_datetime AS DATE))    AS Earliest_Order_Date,
    MAX(CAST(order_datetime AS DATE))    AS Latest_Order_Date,
    MIN(CAST(shipping_datetime AS DATE)) AS Earliest_Shipping_Date,
    MAX(CAST(shipping_datetime AS DATE)) AS Latest_Shipping_Date
FROM Silver.Orders;

-- =================  DimDate  =================

CREATE TABLE Gold.DimDate (
    datekey     INT         NOT NULL PRIMARY KEY,
    full_date   DATE        NOT NULL,
    [year]      INT         NOT NULL,
    [quarter]   INT         NOT NULL,
    [month]     INT         NOT NULL,
    month_name  VARCHAR(20) NOT NULL,
    [day]       INT         NOT NULL,
    day_name    VARCHAR(20) NOT NULL,
    is_weekend  BIT         NOT NULL
);
GO

-- =================  Earliest and latest Date for DimDate  =================

SELECT
    MIN(dt) AS Min_date,
    MAX(dt) AS Max_date
FROM (
    SELECT CAST(order_datetime AS DATE) AS dt FROM Silver.Orders WHERE order_datetime IS NOT NULL
    UNION ALL
    SELECT CAST(shipping_datetime AS DATE) AS dt FROM Silver.Orders WHERE shipping_datetime IS NOT NULL
) AS AllDates;

-- =================  Fillin' DimDate  =================

DECLARE @start_date DATE, @end_date DATE, @current_date DATE;

SELECT
    @start_date = MIN(dt),
    @end_date   = MAX(dt)
FROM (
    SELECT CAST(order_datetime AS DATE) AS dt FROM Silver.Orders WHERE order_datetime IS NOT NULL
    UNION ALL
    SELECT CAST(shipping_datetime AS DATE) AS dt FROM Silver.Orders WHERE shipping_datetime IS NOT NULL
) AS AllDates;

SET @current_date = @start_date;

SELECT @start_date AS start_date, @end_date AS end_date, @current_date AS [current_date];

WHILE @current_date <= @end_date
BEGIN
    INSERT INTO Gold.DimDate (
        datekey,
        full_date,
        [year],
        [quarter],
        [month],
        month_name,
        [day],
        day_name,
        is_weekend
    )
    VALUES (
        CAST(FORMAT(@current_date, 'yyyyMMdd') AS INT),
        @current_date,
        YEAR(@current_date),
        DATEPART(QUARTER, @current_date),
        MONTH(@current_date),
        DATENAME(MONTH, @current_date),
        DAY(@current_date),
        DATENAME(WEEKDAY, @current_date),
        CASE
            WHEN DATEPART(WEEKDAY, @current_date) IN (1, 7) THEN 1
            ELSE 0
        END
    );

    SET @current_date = DATEADD(DAY, 1, @current_date);
END;

-- WHen I ran the filling data for DimDate occured an error
-- Violation of PRIMARY KEY constraint 'PK__DimDate__5CF9631A9BD5A47E'.
-- Cannot insert duplicate key in object 'Gold.DimDate'. The duplicate key value is (20180204).
-- So, i wrote this ( DELETE FROM Gold.DimDate; ) and re-run the filling DimDate again

-- =================  Checking DimDate' values  =================

SELECT * FROM Gold.DimDate;


--           ===============================

-- =================  DimCustomer  =================

SELECT *
INTO Gold.DimCustomer
FROM Silver.Customer;

ALTER TABLE Gold.DimCustomer
ALTER COLUMN customer_id INT NOT NULL;

ALTER TABLE Gold.DimCustomer
ADD CONSTRAINT PK_DimCustomer PRIMARY KEY (customer_id);

--           ===============================

-- =================  DimProduct  =================

SELECT *
INTO Gold.DimProduct
FROM Silver.Product;

ALTER TABLE Gold.DimProduct
ALTER COLUMN product_card_id INT NOT NULL;

ALTER TABLE Gold.DimProduct
ADD CONSTRAINT PK_DimProduct PRIMARY KEY (product_card_id);

--           ===============================

-- =================  DimSalesman  =================

SELECT *
INTO Gold.DimSalesman
FROM Silver.Salesman;

ALTER TABLE Gold.DimSalesman
ALTER COLUMN salesman_id INT NOT NULL;

ALTER TABLE Gold.DimSalesman
ADD CONSTRAINT PK_DimSalesman PRIMARY KEY (salesman_id);

--           ===============================

-- =================  FactOrders  =================

SELECT
    o.order_item_id,
    o.order_id,
    CAST(CONVERT(CHAR(8), CAST(o.order_datetime AS DATE), 112) AS INT) AS datekey,
    CAST(CONVERT(CHAR(8), CAST(o.shipping_datetime AS DATE), 112) AS INT) AS shipping_datekey,
    o.customer_id,
    o.product_card_id,
    o.salesman_id,
    o.order_type,
    o.order_status,
    o.delivery_status,
    o.shipping_mode,
    o.market,
    o.order_region,
    o.order_state,
    o.days_for_shipping_real,
    o.days_for_shipment_sched,
    o.shipping_delay_days,
    o.is_late_delivery,
    o.late_delivery_risk,
    o.order_item_quantity,
    o.unit_price,
    o.order_item_discount,
    o.order_item_total,
    o.line_item_revenue,
    o.benefit_per_order,
    o.order_item_profit_ratio
INTO Gold.FactOrders
FROM Silver.Orders AS o;

ALTER TABLE Gold.FactOrders
ALTER COLUMN order_item_id BIGINT NOT NULL;

ALTER TABLE Gold.FactOrders
ADD CONSTRAINT PK_FactOrders PRIMARY KEY (order_item_id);

--           ===============================

-- =================  1. FK --> DimDate (Order Date)  =================

ALTER TABLE Gold.FactOrders
ADD CONSTRAINT FK_FactOrders_DimDate_Order
    FOREIGN KEY (datekey) REFERENCES Gold.DimDate (datekey);

-- =================  2. FK --> DimDate (Shipping Date)  =================

ALTER TABLE Gold.FactOrders
ADD CONSTRAINT FK_FactOrders_DimDate_Shipping
    FOREIGN KEY (shipping_datekey) REFERENCES Gold.DimDate (datekey);

-- =================  3. FK --> DimCustomer  =================

ALTER TABLE Gold.FactOrders
ADD CONSTRAINT FK_FactOrders_DimCustomer
    FOREIGN KEY (customer_id) REFERENCES Gold.DimCustomer (customer_id);

-- =================  4. FK --> DimProduct  =================

ALTER TABLE Gold.FactOrders
ADD CONSTRAINT FK_FactOrders_DimProduct
    FOREIGN KEY (product_card_id) REFERENCES Gold.DimProduct (product_card_id);

-- =================  5. FK --> DimSalesman  =================

ALTER TABLE Gold.FactOrders
ADD CONSTRAINT FK_FactOrders_DimSalesman
    FOREIGN KEY (salesman_id) REFERENCES Gold.DimSalesman (salesman_id);

--           ===============================

-- =================  Indexes  =================

CREATE INDEX IX_FactOrders_DateKey
    ON Gold.FactOrders (datekey);

CREATE INDEX IX_FactOrders_ShippingDateKey
    ON Gold.FactOrders (shipping_datekey);

CREATE INDEX IX_FactOrders_CustomerId
    ON Gold.FactOrders (customer_id);

CREATE INDEX IX_FactOrders_ProductId
    ON Gold.FactOrders (product_card_id);

CREATE INDEX IX_FactOrders_SalesmanId
    ON Gold.FactOrders (salesman_id);