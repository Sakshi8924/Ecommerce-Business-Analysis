CREATE DATABASE EcommerceDB;
GO

USE EcommerceDB;
GO
CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);
GO

USE EcommerceDB;
GO

SELECT TOP 5 *
FROM customers;

USE EcommerceDB;
GO

BULK INSERT dbo.customers
FROM '/var/opt/mssql/data/olist_customers_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

USE EcommerceDB;
GO

SELECT TOP 10 *
FROM dbo.customers;
GO

SELECT COUNT(*) AS Total_Customers
FROM dbo.customers;
GO

USE EcommerceDB;
GO

CREATE TABLE dbo.orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME2,
    order_approved_at DATETIME2,
    order_delivered_carrier_date DATETIME2,
    order_delivered_customer_date DATETIME2,
    order_estimated_delivery_date DATETIME2
);
GO

USE EcommerceDB;
GO

BULK INSERT dbo.orders
FROM '/var/opt/mssql/data/olist_orders_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

USE EcommerceDB;
GO

CREATE TABLE dbo.order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME2,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);
GO

USE EcommerceDB;
GO

BULK INSERT dbo.order_items
FROM '/var/opt/mssql/data/olist_order_items_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

USE EcommerceDB;
GO

CREATE TABLE dbo.products (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);
GO

USE EcommerceDB;
GO

BULK INSERT dbo.products
FROM '/var/opt/mssql/data/olist_products_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

USE EcommerceDB;
GO

CREATE TABLE dbo.sellers (
    seller_id VARCHAR(50),
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);
GO

USE EcommerceDB;
GO

BULK INSERT dbo.sellers
FROM '/var/opt/mssql/data/olist_sellers_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

USE EcommerceDB;
GO

CREATE TABLE dbo.order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);
GO

USE EcommerceDB;
GO

BULK INSERT dbo.order_payments
FROM '/var/opt/mssql/data/olist_order_payments_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

USE EcommerceDB;
GO

CREATE TABLE dbo.order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title VARCHAR(500),
    review_comment_message VARCHAR(MAX),
    review_creation_date DATETIME2,
    review_answer_timestamp DATETIME2
);
GO


USE EcommerceDB;
GO

ALTER TABLE dbo.order_reviews
ALTER COLUMN review_comment_message VARCHAR(4000);
GO

USE EcommerceDB;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'order_reviews';
GO


USE EcommerceDB;
GO

BULK INSERT dbo.order_reviews
FROM '/var/opt/mssql/data/order_reviews_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

USE EcommerceDB;
GO

SELECT COUNT(*) AS Total_Reviews
FROM dbo.order_reviews;
GO

USE EcommerceDB;
GO

CREATE TABLE dbo.geolocation (
    geolocation_zip_code_prefix INT,
    geolocation_lat DECIMAL(10,7),
    geolocation_lng DECIMAL(10,7),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);
GO

USE EcommerceDB;
GO

BULK INSERT dbo.geolocation
FROM '/var/opt/mssql/data/olist_geolocation_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

SELECT COUNT(*) AS Total_Geolocation
FROM dbo.geolocation;
GO

USE EcommerceDB;
GO

CREATE TABLE dbo.product_category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);
GO

USE EcommerceDB;
GO

BULK INSERT dbo.product_category_translation
FROM '/var/opt/mssql/data/product_category_name_translation.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);
GO

SELECT COUNT(*) AS Total_Categories
FROM dbo.product_category_translation;
GO

USE EcommerceDB;
GO

SELECT 
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

USE EcommerceDB;
GO

SELECT
    COUNT(DISTINCT order_id) AS Total_Orders,
    SUM(price) AS Total_Revenue,
    AVG(price) AS Average_Order_Item_Value
FROM dbo.order_items;
GO

USE EcommerceDB;
GO

SELECT
    YEAR(o.order_purchase_timestamp) AS Sales_Year,
    MONTH(o.order_purchase_timestamp) AS Sales_Month,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    SUM(oi.price) AS Monthly_Revenue
FROM dbo.orders o
INNER JOIN dbo.order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)
ORDER BY
    Sales_Year,
    Sales_Month;
GO

USE EcommerceDB;
GO

SELECT TOP 10
    COALESCE(
        pct.product_category_name_english,
        p.product_category_name
    ) AS Product_Category,
    COUNT(oi.order_item_id) AS Items_Sold,
    SUM(oi.price) AS Total_Revenue
FROM dbo.order_items oi
INNER JOIN dbo.products p
    ON oi.product_id = p.product_id
LEFT JOIN dbo.product_category_translation pct
    ON p.product_category_name = pct.product_category_name
GROUP BY
    COALESCE(
        pct.product_category_name_english,
        p.product_category_name
    )
ORDER BY Total_Revenue DESC;
GO

USE EcommerceDB;
GO

SELECT TOP 10
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(oi.order_item_id) AS Items_Sold,
    SUM(oi.price) AS Total_Revenue
FROM dbo.sellers s
INNER JOIN dbo.order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY Total_Revenue DESC;
GO

USE EcommerceDB;
GO

SELECT TOP 10
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS Total_Customers
FROM dbo.customers
GROUP BY customer_state
ORDER BY Total_Customers DESC;
GO

USE EcommerceDB;
GO

SELECT
    payment_type,
    COUNT(*) AS Total_Payments,
    SUM(payment_value) AS Total_Payment_Value
FROM dbo.order_payments
GROUP BY payment_type
ORDER BY Total_Payment_Value DESC;
GO

USE EcommerceDB;
GO

SELECT
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS Delivery_Status,
    COUNT(*) AS Total_Orders
FROM dbo.orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
GROUP BY
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END;
GO

USE EcommerceDB;
GO

SELECT
    review_score,
    COUNT(*) AS Total_Reviews,
    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER()
        AS DECIMAL(5,2)
    ) AS Review_Percentage
FROM dbo.order_reviews
GROUP BY review_score
ORDER BY review_score DESC;
GO

USE EcommerceDB;
GO

SELECT
    order_status,
    COUNT(*) AS Total_Orders
FROM dbo.orders
GROUP BY order_status
ORDER BY Total_Orders DESC;
GO

USE EcommerceDB;
GO

SELECT
    AVG(
        CAST(
            DATEDIFF(
                DAY,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) AS DECIMAL(10,2)
        )
    ) AS Average_Delivery_Days
FROM dbo.orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;
GO