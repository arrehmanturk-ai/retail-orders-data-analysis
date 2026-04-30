CREATE TABLE df_orders (
    [order_id]     INT PRIMARY KEY,
    [order_date]   DATE,
    [ship_mode]    VARCHAR(20),
    [segment]      VARCHAR(20),
    [country]      VARCHAR(20),
    [city]         VARCHAR(20),
    [state]        VARCHAR(20),
    [postal_code]  VARCHAR(20),
    [region]       VARCHAR(20),
    [category]     VARCHAR(20),
    [sub_category] VARCHAR(20),
    [product_id]   VARCHAR(50),
    [quantity]     INT,
    [discount]     DECIMAL(7,2),
    [sale_price]   DECIMAL(7,2),
    [profit]       DECIMAL(7,2)
);

-- Verify load
SELECT TOP 5 * FROM df_orders;


-- 1. TOP 20 HIGHEST REVENUE GENERATING PRODUCTS
SELECT TOP 20
    product_id,
    SUM(sale_price) AS total_sales
FROM df_orders
GROUP BY product_id
ORDER BY total_sales DESC;


-- 2. TOP 10 HIGHEST SELLING PRODUCTS IN EACH REGION
WITH cte AS (
    SELECT
        region,
        product_id,
        SUM(sale_price) AS sales
    FROM df_orders
    GROUP BY region, product_id
)
SELECT *
FROM (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY region ORDER BY sales DESC) AS rn
    FROM cte
) ranked
WHERE rn <= 10
ORDER BY region, rn;


-- 3. REGION-WISE SALES AND PROFIT ANALYSIS
SELECT
    region,
    SUM(sale_price)  AS total_sales,
    SUM(profit)      AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sale_price), 0) * 100, 2) AS profit_margin_pct
FROM df_orders
GROUP BY region
ORDER BY total_profit DESC;


-- 4. CATEGORY & SUB-CATEGORY PERFORMANCE
SELECT
    category,
    sub_category,
    SUM(sale_price)  AS total_sales,
    SUM(profit)      AS total_profit,
    SUM(quantity)    AS total_units,
    ROUND(SUM(profit) / NULLIF(SUM(sale_price), 0) * 100, 2) AS profit_margin_pct
FROM df_orders
GROUP BY category, sub_category
ORDER BY total_profit DESC;


-- 5. DISCOUNT IMPACT ON PROFIT
SELECT
    discount,
    COUNT(*)         AS total_orders,
    SUM(sale_price)  AS total_sales,
    SUM(profit)      AS total_profit,
    ROUND(AVG(profit), 2) AS avg_profit_per_order
FROM df_orders
GROUP BY discount
ORDER BY discount;


-- 6. MONTHLY SALES TREND (Year-over-Year)
SELECT
    YEAR(order_date)  AS order_year,
    MONTH(order_date) AS order_month,
    SUM(sale_price)   AS total_sales,
    SUM(profit)       AS total_profit
FROM df_orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;


-- 7. SEGMENT-WISE PERFORMANCE
SELECT
    segment,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(sale_price)           AS total_sales,
    SUM(profit)               AS total_profit,
    ROUND(AVG(sale_price), 2) AS avg_order_value
FROM df_orders
GROUP BY segment
ORDER BY total_sales DESC;


-- 8. SHIP MODE USAGE & PROFITABILITY
SELECT
    ship_mode,
    COUNT(*)        AS total_orders,
    SUM(sale_price) AS total_sales,
    SUM(profit)     AS total_profit
FROM df_orders
GROUP BY ship_mode
ORDER BY total_orders DESC;
