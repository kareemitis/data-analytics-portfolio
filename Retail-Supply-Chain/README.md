# Retail Supply Chain – Data Warehouse & Power BI Analytics

An end-to-end data warehouse and business intelligence project built using SQL Server and Power BI. The project transforms raw retail supply chain data through a Bronze, Silver, and Gold architecture, ending with an interactive four-page Power BI dashboard.

## 📊 Demo & Overview

- **LinkedIn Post:** [View Project Insights](https://lnkd.in/p/eQA6J6Rg)
- **SQL Scripts & Data Warehouse:** Includes Bronze data validation, Silver transformations, Gold star schema, and the database diagram.
- **Power BI Report:** Four interactive dashboard pages connected to the Gold layer.

## 📸 Architecture & Dashboard Preview

### Gold Layer – Star Schema

![Gold Star Schema](00_StarSchemaModel.png)

### Power BI Dashboard Pages

**01. Sales & Profitability**

![Sales Dashboard](01_Sales_Profitability.png)

**02. Delivery & Logistics**

![Delivery Dashboard](02_Delivery_Logistics.png)

**03. Customer Segmentation**

![Customer Dashboard](03_CustomerSegmentation.png)

**04. Product & Category**

![Product Dashboard](04_Product_Category.png)

## 📈 Key Business Insights

The analysis revealed several findings across sales, delivery, customers, and product performance:

- **Market Performance:** Europe generated the highest revenue at **$9.76M**.
- **Profitability:** Pacific Asia recorded the lowest profit margin at **11.54%**.
- **Delivery Performance:** First Class shipping had the highest late delivery rate at **95.32%**.
- **Customer Segmentation:** The Consumer segment contributed **51.93%** of total revenue, equivalent to **$17.16M**.
- **Product Performance:** Fishing was the highest-revenue category at **$6.23M**, while the Low price tier recorded the lowest profit margin at **11.93%**.

## 🏗️ Data Warehouse & ETL Structure

The project follows a Medallion Architecture to separate raw data ingestion, data cleansing, and analytical modeling.

### Bronze Layer – Raw Data Ingestion
- Imported the original Orders, Customers, and Products CSV files into SQL Server.
- Preserved the source data before applying transformations.

### Validation – Data Quality Checks
- Checked missing values and blanks.
- Identified invalid data types using `TRY_CAST`.
- Checked duplicate business keys.
- Reviewed categorical values and inconsistent labels.
- Checked orphan records and invalid ranges.

### Silver Layer – Data Cleaning & Transformation
- Converted raw columns into appropriate data types.
- Standardized text values and handled missing data.
- Created derived columns such as customer full name, full address, shipping delay, and product price tier.
- Applied business rules and prepared clean tables for dimensional modeling.

### Gold Layer – Star Schema
- Built a dimensional model centered around `FactOrders`.
- Created `DimDate`, `DimCustomer`, `DimProduct`, and `DimSalesman`.
- Defined primary and foreign keys, relationships, and indexes.
- Designed the fact table at order-item level, using `order_item_id` as the row identifier.

## 📊 Power BI Reporting

The Power BI report contains four interactive pages:

1. **Sales & Profitability:** Analyzes revenue, profit, and margin across markets and product categories.
2. **Delivery & Logistics:** Evaluates late delivery performance across shipping modes and markets.
3. **Customer Segmentation:** Explores revenue contribution and customer distribution by segment and geography.
4. **Product & Category:** Compares product categories, units sold, revenue, and profitability across price tiers.

The report uses explicit DAX measures, a dedicated measures table, and a star schema with single-direction relationships from dimensions to the fact table.

## 🛠️ Tools & Technologies

- **SQL Server & SSMS:** Database creation, data ingestion, validation, ETL, and dimensional modeling.
- **T-SQL:** Data profiling, cleansing, transformations, constraints, and indexing.
- **Power BI Desktop:** Data modeling, DAX measures, and interactive dashboards.
- **DAX:** Business KPIs, revenue, orders, estimated profit, profit margin, and delivery performance.
- **CSV Flat Files:** Original Orders, Customers, and Products datasets.

