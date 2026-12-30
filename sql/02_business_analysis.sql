USE EcommerceDB;
GO

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT order_id) AS Unique_Orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS Duplicate_Rows
FROM dbo.orders;
GO

SELECT *
INTO dbo.orders_clean
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY order_id
               ORDER BY order_id
           ) AS rn
    FROM dbo.orders
) AS t
WHERE rn = 1;

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT order_id) AS Unique_Orders
FROM dbo.orders_clean;

SELECT
    order_status,
    COUNT(DISTINCT order_id) AS Total_Orders
FROM dbo.orders_clean
GROUP BY order_status
ORDER BY Total_Orders DESC;

SELECT
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS Delivery_Status,
    COUNT(DISTINCT order_id) AS Total_Orders
FROM dbo.orders_clean
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
GROUP BY
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END;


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
FROM dbo.orders_clean
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

USE EcommerceDB;
GO

-- 1. Overall Sales Performance

SELECT
    COUNT(DISTINCT order_id) AS Total_Orders,
    SUM(price) AS Total_Revenue,
    AVG(price) AS Average_Order_Item_Value
FROM dbo.order_items;
GO

-- 2. Monthly Revenue Trend

SELECT
    FORMAT(o.order_purchase_timestamp, 'yyyy-MM') AS Order_Month,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    SUM(oi.price) AS Monthly_Revenue
FROM dbo.orders_clean o
INNER JOIN dbo.order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY FORMAT(o.order_purchase_timestamp, 'yyyy-MM')
ORDER BY Order_Month;
GO

-- 3. Top 10 Product Categories

SELECT TOP 10
    COALESCE(
        pct.product_category_name_english,
        p.product_category_name
    ) AS Product_Category,
    COUNT(oi.product_id) AS Items_Sold,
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


-- 4. Top 10 Sellers

SELECT TOP 10
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(oi.product_id) AS Items_Sold,
    SUM(oi.price) AS Total_Revenue
FROM dbo.order_items oi
INNER JOIN dbo.sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY Total_Revenue DESC;
GO

-- 5. Customer Distribution by State

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS Total_Customers
FROM dbo.customers
GROUP BY customer_state
ORDER BY Total_Customers DESC;
GO


-- 6. Payment Method Analysis

SELECT
    payment_type,
    COUNT(*) AS Total_Payments,
    SUM(payment_value) AS Total_Payment_Value
FROM dbo.order_payments
GROUP BY payment_type
ORDER BY Total_Payment_Value DESC;
GO


-- 7. Delivery Performance Analysis

SELECT
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS Delivery_Status,
    COUNT(DISTINCT order_id) AS Total_Orders
FROM dbo.orders_clean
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


-- 8. Customer Review Analysis

SELECT
    review_score,
    COUNT(*) AS Total_Reviews,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Review_Percentage
FROM dbo.order_reviews
GROUP BY review_score
ORDER BY review_score DESC;
GO


-- 9. Order Status Analysis

SELECT
    order_status,
    COUNT(DISTINCT order_id) AS Total_Orders
FROM dbo.orders_clean
GROUP BY order_status
ORDER BY Total_Orders DESC;
GO


-- 10. Average Delivery Time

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
FROM dbo.orders_clean
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;
GO