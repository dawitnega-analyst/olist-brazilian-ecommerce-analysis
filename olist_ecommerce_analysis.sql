/* ==========================================================
	PROJECT: Olist Brazilian E-Commerce Analysis
    DATABASE: olist_ecommerce
    TOOL: MySQL 8.0.46
    
    OBJECTIVE: 
    Analyze e-commerce sales, customers, products, payments,
    delivery performance, reviews, and seller performance.
    
    DATA SOURCE:
    Olist Brazilian E-Commerce Public Dataset
    
    =========================================================== */
    
/* ============================================================
		SECTION 1: DATABASE SETUP
	=========================================================== */
       
USE olist_ecommerce;

/* ============================================================
	SECTION 2: SOURCE DATA OVERVIEW
    Original imported tables and initial row counts.
    Original tables are preserved without modification. 
    Initial row counts provide a baseline for subsequent data cleaning 
    and data quality checks.
    ============================================================ */
    
SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM olist_customers

UNION ALL

SELECT 'geolocation', COUNT(*)
FROM olist_geolocation

UNION ALL

SELECT 'order_items', COUNT(*)
FROM olist_order_items

UNION ALL

SELECT 'orders', COUNT(*)
FROM olist_orders

UNION ALL

SELECT 'order_reviews', COUNT(*)
FROM olist_order_reviews

UNION ALL 

SELECT 'products', COUNT(*)
FROM olist_products

UNION ALL

SELECT 'sellers', COUNT(*)
FROM olist_sellers

UNION ALL

SELECT 'order_payments', COUNT(*)
FROM olist_order_payments

UNION ALL

SELECT 'category_translation', COUNT(*)
FROM product_category_name_translation;


/* ============================================================= 
	SECTION 3: DATA CLEANING
    Nine cleaned analytical tables were created while preserving 
    all original source tables. 
	
    Cleaned tables:
    1. orders_clean
    2. products_clean
    3. customers_clean
    4. geolocation_clean
    5. order_items_clean
    6. payments_clean
    7. sellers_clean
    8. reviews_clean
    9. categories_clean
    
    key transformations:
    - Replaced zero-date placeholders with NULL values.
    - Standardized ZIP code prefixes to five characters. 
    - Converted blank product categories to NULL. 
    - Added flags for zero-freight and zero-payment records. 
    - Preserved unusual but potentially valid records for analysis. 
    
    Original source tables were retained unchanged. 
    ============================================================= */

/* ---------------------------------------------------------------
	3.1 Remove previously created cleaning tables
    -------------------------------------------------------------- */

DROP TABLE IF EXISTS categories_clean;
DROP TABLE IF EXISTS reviews_clean;
DROP TABLE IF EXISTS sellers_clean;
DROP TABLE IF EXISTS payments_clean;
DROP TABLE IF EXISTS order_items_clean;
DROP TABLE IF EXISTS geolocation_clean;
DROP TABLE IF EXISTS customers_clean;
DROP TABLE IF EXISTS products_clean;
DROP TABLE IF EXISTS orders_clean;

/* ---------------------------------------------------------------------------------
	3.2 CREATE CLEANED ANALYTICAL TABLES
	-------------------------------------------------------------------------------- */
 -- Clean Orders   
CREATE TABLE orders_clean AS
SELECT
	order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    CASE
		WHEN YEAR(order_approved_at) = 0 THEN NULL 
        ELSE order_approved_at
	END AS order_approved_at,
    CASE 
		WHEN YEAR(order_delivered_carrier_date) = 0 THEN NULL 
        ELSE order_delivered_carrier_date
	END AS order_delivered_carrier_date,
    CASE 
		WHEN YEAR(order_delivered_customer_date) = 0 THEN NULL 
        ELSE order_delivered_customer_date
	END AS order_delivered_customer_date,
    order_estimated_delivery_date
FROM olist_orders;

-- Products Clean
CREATE TABLE products_clean AS
SELECT
	product_id,
    CASE
		WHEN TRIM(product_category_name) = ''
			THEN NULL 
		ELSE TRIM(product_category_name)
	END AS product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM olist_products;

-- Customers Clean
CREATE TABLE customers_clean AS
SELECT 
	customer_id,
    customer_unique_id,
    customer_zip_code_prefix AS original_zip_prefix,
    LPAD(customer_zip_code_prefix, 5, '0') AS zip_code_prefix,
    customer_city,
    customer_state
FROM olist_customers;

-- Geolocation Clean
CREATE TABLE geolocation_clean AS
SELECT
	LPAD(geolocation_zip_code_prefix, 5, '0') AS zip_code_prefix,
    geolocation_zip_code_prefix AS original_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
FROM olist_geolocation;

-- Order Items Clean
CREATE TABLE order_items_clean AS
SELECT
	order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value,
	CASE  
		WHEN freight_value = 0 THEN 1
        ELSE 0
	END AS zero_freight_flag
FROM olist_order_items;

-- Payments Clean
CREATE TABLE payments_clean AS
SELECT
	order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    CASE
		WHEN payment_value = 0 THEN 1
        ELSE 0
	END AS zero_payment_flag
FROM olist_order_payments;

-- Sellers Clean
CREATE TABLE sellers_clean AS 
SELECT
	seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM olist_sellers;

-- Reviews Clean 
CREATE TABLE reviews_clean AS
SELECT
	review_id,
    order_id,
    review_score,
    review_comment_title,
    CASE
		WHEN YEAR(review_creation_date) = 0 THEN NULL 
        ELSE review_creation_date
	END AS review_creation_date,
    CASE 
		WHEN YEAR(review_answer_timestamp) = 0 THEN NULL 
		ELSE review_answer_timestamp
	END AS review_answer_timestamp
FROM olist_order_reviews;

-- Categories Clean 
CREATE TABLE categories_clean AS
SELECT
	product_category_name,
    product_category_name_english
FROM product_category_name_translation;

/* ==============================================================
	SECTION 4: DATA QUALITY ASSESSMENT 
    
    - Missing values and blank values. 
    - Duplicate records and identifiers. 
    - Invalid and zero values. 
    - Date inconsistencies. 
    - ZIP code formatting and geographic inconsistencies. 
    - Referential integrity between related tables. 
    
    Key findings:
    - No orphan records were found in the tested relationships. 
    - Zero-date placeholders were converted to NULL.
    - Blank product categories were converted to NULL. 
    - Zero-freight and zero-payment recorder were preserved and flagged. 
    - Some geographic inconsistencies were identified and retained. 
    - All review creation timestamps were zero-date placeholders and converted to NULL. 
    
    Original source tables were preserved unchanged; questionable records were not 
    automatically deleted without sufficient evidence. 
    ============================================================== */

/* -------------------------------------------------------------
	4.1 VERIFY ORIGINAL VS CLEANED TABLE ROW COUNTS
    ------------------------------------------------------------ */

WITH row_validation AS (
	SELECT
		'orders' AS table_name,
		(SELECT COUNT(*) FROM olist_orders) AS original_rows,
		(SELECT COUNT(*) FROM orders_clean) AS cleaned_rows
	UNION ALL
	SELECT
		'products',
		(SELECT COUNT(*) FROM olist_products),
		(SELECT COUNT(*) FROM products_clean)
	UNION ALL
	SELECT
		'customers',
		(SELECT COUNT(*) FROM olist_customers),
		(SELECT COUNT(*) FROM customers_clean)
	UNION ALL
	SELECT
		'geolocation',
		(SELECT COUNT(*) FROM olist_geolocation),
		(SELECT COUNT(*) FROM geolocation_clean)
	UNION ALL
	SELECT
		'order_items',
		(SELECT COUNT(*) FROM olist_order_items),
		(SELECT COUNT(*) FROM order_items_clean)
	UNION ALL
	SELECT
		'payments',
		(SELECT COUNT(*) FROM olist_order_payments),
		(SELECT COUNT(*) FROM payments_clean)
	UNION ALL
	SELECT
		'sellers',
		(SELECT COUNT(*) FROM olist_sellers),
		(SELECT COUNT(*) FROM sellers_clean)
	UNION ALL
	SELECT
		'reviews',
		(SELECT COUNT(*) FROM olist_order_reviews),
		(SELECT COUNT(*) FROM reviews_clean)
	UNION ALL
	SELECT
		'categories',
		(SELECT COUNT(*) FROM product_category_name_translation),
		(SELECT COUNT(*) FROM categories_clean)
)
SELECT
	table_name,
    original_rows,
    cleaned_rows,
    CASE 
		WHEN original_rows = cleaned_rows THEN 'PASS'
        ELSE 'CHECK'
	END AS validation_status
FROM row_validation;

/* =============================================================== 
	SECTION 5: EXPLORATORY DATA ANALYSIS (EDA)
    ================================================================= */
/* =================================================================
   5.1 Sales Performance
  ================================================================= */ 
   
/* ------------------------------------------------------------------
		5.1.1 MONTHLY SALES PERFORMANCE
	----------------------------------------------------------------- */

SELECT
	DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS freight_revenue
FROM orders_clean o 
JOIN order_items_clean oi 
	ON o.order_id = oi.order_id
WHERE YEAR(o.order_purchase_timestamp) <> 0
GROUP BY
	DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;

/* ----------------------------------------------------------------
	5.1.2 ANNUAL SALES PERFORMANCE
    ---------------------------------------------------------------- */
    
SELECT 
	YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_ID) AS total_orders,
    COUNT(oi.order_item_id) AS items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS freight_revenue
FROM orders_clean o 
JOIN order_items_clean oi 
	ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;

/* -----------------------------------------------------------------
	5.1.3 YEAR-OVER-YEAR GROWTH
    Comparable period: January-August
    ----------------------------------------------------------------- */
    
SELECT
	YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS freight_revenue
FROM orders_clean o 
JOIN order_items_clean oi 
	ON o.order_id = oi.order_id
WHERE YEAR(o.order_purchase_timestamp) IN (2017, 2018)
	AND MONTH(o.order_purchase_timestamp) BETWEEN 1 AND 8
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;

/* ------------------------------------------------------------------
	5.1.4 ANNUAL AVERAGE ORDER VALUE (AOV)
    ------------------------------------------------------------------ */

SELECT
	YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.price) /COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders_clean o 
JOIN order_items_clean oi 
	ON o.order_id = oi.order_id
WHERE YEAR(o.order_purchase_timestamp) <> 0
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;

/* -----------------------------------------------------------------------------------
	5.1.5  MONTHLY AVERAGE ORDER VALUE (AOV)
    ---------------------------------------------------------------------------------- */

SELECT
	DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.price)/COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders_clean o 
JOIN order_items_clean oi
	ON o.order_id = oi.order_id
WHERE YEAR(o.order_purchase_timestamp) <> 0
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;

/* ==================================================================
5.2 PRODUCT AND CATEGORY PERFORMANCE
================================================================= */
/* -------------------------------------------------------------------
	5.2.1 TOP 15 PRODUCT CATEGORIES BY REVENUE
    ------------------------------------------------------------------- */
    
SELECT
	COALESCE( 
		ct.product_category_name_english,
        'untranslated / unknown'
	) AS product_category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM order_items_clean oi 
JOIN products_clean p 
	ON oi.product_id = p.product_id
LEFT JOIN categories_clean ct 
	ON p.product_category_name = ct.product_category_name
GROUP BY
	COALESCE( 
		ct.product_category_name_english,
        'untranslated / unknown'
	)
ORDER BY product_revenue DESC
LIMIT 15;

/* ----------------------------------------------------------------------
	 5.2.2 HIGHEST AVERAGE ITEM PRICE BY CATEGORY
     minimum threshold: 100 items
     -------------------------------------------------------------------- */

SELECT
	COALESCE( 
		ct.product_category_name_english,
        'untranslated/unknown'
	) AS product_category,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM order_items_clean oi 
JOIN products_clean p 
	ON oi.product_id = p.product_id
LEFT JOIN categories_clean ct 
	ON p.product_category_name = ct.product_category_name
GROUP BY
	COALESCE(
		ct.product_category_name_english, 'untranslated/unknown'
	)
HAVING COUNT(*) >= 100
ORDER BY average_item_price DESC
LIMIT 15;

/* -----------------------------------------------------------------
	5.2.3 CATEGORY REVENUE VS CUSTOMER SATISFACTION 
    Minimum thrshold: 500 reviews
    ----------------------------------------------------------------- */

WITH category_sales AS (
	SELECT
		p.product_category_name,
        COUNT(oi.order_item_id) AS items_sold,
        ROUND(SUM(oi.price), 2) AS product_revenue
	FROM order_items_clean oi
    JOIN products_clean p 
		ON oi.product_id = p.product_id 
	WHERE p.product_category_name IS NOT NULL 
    GROUP BY p.product_category_name 
),
category_reviews AS (
	SELECT DISTINCT 
		p.product_category_name,
        r.order_id,
        r.review_id,
        r.review_score
	FROM (
		SELECT DISTINCT
			oi.product_id,
            oi.order_id
		FROM order_items_clean oi 
	) x
    JOIN products_clean p 
		ON x.product_id = p.product_id
	JOIN reviews_clean r 
		ON x.order_id = r.order_id
	WHERE p.product_category_name IS NOT NULL 
),
review_summary AS (
	SELECT
		product_category_name ,
        COUNT(*) AS total_reviews, 
        ROUND(AVG(review_score), 2) AS average_review_score
	FROM category_reviews
    GROUP BY product_category_name 
) 
SELECT 
	cs.product_category_name AS product_category,
    cs.items_sold,
    cs.product_revenue,
    rs.total_reviews,
    rs.average_review_score
FROM category_sales cs
JOIN review_summary rs
	ON cs.product_category_name = rs.product_category_name 
WHERE rs.total_reviews >=500
ORDER BY cs.product_revenue DESC;
/* ==================================================================
    5.3 CUSTOMER PURCHASING BEHAVIOR
    ================================================================= */

SELECT
	customer_order_count,
    COUNT(*) AS total_customers,
    ROUND( 
		COUNT(*) * 100.0 / 
        SUM(COUNT(*)) OVER(),
        2
	) AS customer_percentage
FROM (
	SELECT
		c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS customer_order_count
	FROM customers_clean c 
    JOIN orders_clean o 
		ON c.customer_id = o.customer_id
	GROUP BY c.customer_unique_id
) AS customer_behavior
GROUP BY customer_order_count
ORDER BY customer_order_count;

/* ==================================================================
    5.4 PAYMENT METHOD ANALYSIS
    ================================================================= */
/* ------------------------------------------------------------------
	5.4.1 PAYMENT METHOD DISTRIBUTION
    -----------------------------------------------------------------*/
    
SELECT 
	payment_type,
    COUNT(*) AS payment_records,
    COUNT(DISTINCT order_id) AS orders_using_method,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS average_payment_value
FROM payments_clean
GROUP BY payment_type
ORDER BY total_payment_value DESC;

/* ==================================================================
    5.5 Delivery Performance
    ================================================================= */
/* ------------------------------------------------------------------
	5.5.1 ACTUAL VS ESTIMATED DELIVERY TIME
    Delivered orders with valid delivery dates
    ----------------------------------------------------------------- */

SELECT 
	order_status,
    COUNT(*) AS total_order,
    ROUND(
		AVG(
			DATEDIFF(
				order_delivered_customer_date,
                order_purchase_timestamp
			)
		), 2 
	) AS avg_delivery_days,
    ROUND( 
		AVG( 
			DATEDIFF(
				order_estimated_delivery_date,
                order_purchase_timestamp
			)
		), 2
	) AS avg_estimated_days
FROM orders_clean 
WHERE order_status = 'delivered'
	AND order_delivered_customer_date IS NOT NULL
    AND order_estimated_delivery_date IS NOT NULL 
GROUP BY order_status;

/* ------------------------------------------------------------------
	5.5.2 EARLY VS ON TIME VS LATE DELIVERIES
    Classification based on calendar days
    ----------------------------------------------------------------- */
SELECT
	CASE 
		WHEN DATEDIFF( 
			 order_delivered_customer_date,
			 order_estimated_delivery_date
		) < 0 THEN 'Early'
		WHEN DATEDIFF( 
			order_delivered_customer_date,
			 order_estimated_delivery_date
		) = 0 THEN 'On Time'
		ELSE 'Late'
	END AS delivery_performance,
    COUNT(*) AS total_orders,
    ROUND(
		COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
	) AS percentage
FROM orders_clean
WHERE order_status = 'delivered'
	AND order_delivered_customer_date IS NOT NULL
    AND order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_performance
ORDER BY total_orders DESC;
/* ==================================================================
    5.6 REVIEW AND CUSTOMER SATISFACTION
    ================================================================= */

/* ------------------------------------------------------------------
	 5.6.1 OVERALL REVIEW SCORE DISTRIBUTION
     ---------------------------------------------------------------- */

SELECT
	review_score,
    COUNT(*) AS total_reviews,
    ROUND( 
		COUNT(*) * 100.0 / 
        SUM(COUNT(*)) OVER(), 
        2
	) AS percentage
FROM reviews_clean
GROUP BY review_score
ORDER BY review_score;

/* ------------------------------------------------------------------ 
	5.6.2 REVIEW SCORES BY DELIVERY PERFORMANCE
    Uses calendar-day comparison
    ----------------------------------------------------------------- */
	
SELECT
	CASE
		WHEN DATEDIFF( 
			o.order_delivered_customer_date,
            o.order_estimated_delivery_date
		) <= 0
        THEN 'Early or On Time'
		ELSE 'Late'
	END AS delivery_performance,
    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM orders_clean o 
JOIN reviews_clean r 
	ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
	AND o.order_delivered_customer_date IS NOT NULL 
    AND o.order_estimated_delivery_date IS NOT NULL 
GROUP BY delivery_performance
ORDER BY average_review_score DESC;

/* -----------------------------------------------------------------
	5.6.3 CUSTOMER REVIEW RATINGS BY PRODUCT CATEGORY
    Minimum threshold: 100 reviews
    ----------------------------------------------------------------- */

WITH category_reviews AS (
	SELECT DISTINCT 
		p.product_category_name,
        r.order_id,
        r.review_id,
        r.review_score
	FROM order_items_clean oi 
    JOIN products_clean p 
		ON oi.product_id = p.product_id
	JOIN reviews_clean r 
		ON oi.order_id = r.order_id
	WHERE p.product_category_name IS NOT NULL
)
SELECT 	
	product_category_name AS product_category,
    COUNT(*) AS total_reviews,
    ROUND(AVG(review_score), 2) AS average_review_score
FROM category_reviews
GROUP BY product_category_name
HAVING COUNT(*) >= 100 
ORDER BY average_review_score DESC;

/* ==================================================================
    5.7 Seller Performance
    ================================================================= */
/* ------------------------------------------------------------------
	5.7.1 TOP 15 SELLERS BY PRODUCT REVENUE
    ----------------------------------------------------------------- */

SELECT
	oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM order_items_clean oi 
JOIN sellers_clean s 
	ON oi.seller_id = s.seller_id
GROUP BY 
	oi.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY product_revenue DESC
LIMIT 15;

/* -----------------------------------------------------------------
	5.7.2 TOP 10 SELLERS SHARE OF TOTAL REVENUE
    ---------------------------------------------------------------- */

WITH seller_revenue AS (
	SELECT
		seller_id,
        SUM(price) AS revenue
	FROM order_items_clean
    GROUP BY seller_id
),
ranked_sellers AS (
	SELECT
		seller_id,
        revenue,
        ROW_NUMBER() OVER(
			ORDER BY revenue DESC, seller_id ASC
		) AS revenue_rank
	FROM seller_revenue
)
SELECT
	COUNT(*) AS total_sellers,
    ROUND(SUM(REVENUE), 2) AS marketplace_revenue,
    ROUND( 
		SUM(
			CASE 
				WHEN revenue_rank <= 10 THEN revenue
                ELSE 0
			END
		), 2
	) AS top_10_revenue,
    ROUND( 
		SUM(
			CASE
				WHEN revenue_rank <= 10 THEN revenue
                ELSE 0
			END
		) * 100.0 / SUM(revenue),
        2
        ) AS top_10_percentage
FROM ranked_sellers;

/* ==================================================================
    5.8 GEOGRAPHIC ANALYSIS
    ================================================================= */
/*-------------------------------------------------------------------
	5.8.1 SELLER PERFORMANCE BY STATE
    ----------------------------------------------------------------- */

SELECT
	s.seller_state,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price),2) AS product_revenue
FROM sellers_clean s 
JOIN order_items_clean oi 
	ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY product_revenue DESC;

/* -----------------------------------------------------------------
	5.8.2 CUSTOMER PURCHASING ACTIVITY BY STATE
    ---------------------------------------------------------------- */

SELECT
	c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM customers_clean c 
JOIN orders_clean o 
	ON c.customer_id = o.customer_id
JOIN order_items_clean oi 
	ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY product_revenue DESC;

/* -----------------------------------------------------------------
	5.8.3 AVERAGE ORDER VALUE BY CUSTOMER STATE
    Minimum threshold: 100 orders
    ----------------------------------------------------------------- */

SELECT 
	c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND( 
		SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
	) AS average_order_value
FROM customers_clean c
JOIN orders_clean o 
	ON c.customer_id = o.customer_id
JOIN order_items_clean oi 
	ON o.order_id = oi.order_id
GROUP BY c.customer_state
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY average_order_value DESC;

/* ==================================================================
	SECTION 6: BUSINESS INSIGHTS
    ================================================================== */
/* -------------------------------------------------------------------
	6.1 KEY BUSINESS FINDINGS
    
    1. SALES GROWTH
		Product revenue increased by approximately 137.3%
        between January-August 2017 and January-August 2018.
        
	2. AVERAGE ORDER VALUE 
		AOV remained relatively stable between 2017 and 2018,
        suggesting revenue growth was primarily associated 
        with increased order volume.
        
    3. PRODUCT CATEGORIES
		Health & Beauty and Watches & Gifts were the 
        leading categories by product revenue.
        
	4. CUSTOMER SATISFACTION 
		Approximately 96.88% of customers placed
        only one order during the observed dataset period.
        
	5. PAYMENT METHODS 
		Credit cards represented the largest share of 
        payment activity and value. 
	
    6. DELIVERY PERFORMANCE 
		Approximately 93.23% of delivered orders arrived
        before or on the estimated delivery date.
        Approximately 6.77% arrived late. 
	
    7. CUSTOMER SATISFACTION 
		Orders delivered early/on-time received an average review score of 4.29/5,
        compared with 2.27/5 for late deliveries. 
        
	8. SELLER CONCENTRATION 
		The top 10 sellers generated approximately 13.15%
        of total product revenue. 
        
	9. GEOGRAPHIC PERFORMANCE 
		Sao Paulo had the largest seller presence and
        generated the highest total seller revenue. 
        
	10. CATEGORY SATISFACTION 
		Office Furniture was among the lowest-rated
        categories, while Books General Interest was 
        among the highest-rated. 
	----------------------------------------------------------------- */
        
/* ===================================================================
	SECTION 7: CONCLUSION AND RECOMMENDATIONS
    ================================================================== */
    
/* --------------------------------------------------------------------
	7.1 BUSINESS RECOMMENDATIONS
    
	1. CUSTOMER RETENTION 
		Develop loyalty programs, personalized offers, and
        targeted marketing campaigns to encourage repeat purchases. 
        
	2. DELIVERY PERFORMANCE 
		Investigate the causes of late deliveries and identify opportunities 
        to improve logistics and delivery reliability.
        
	3. PRODUCT CATEGORY MANAGEMENT
		Monitor customer feedback and operational performance
        in high-revenue but lower-rated product categories. 
        
	4. SELLER DEVELOPMENT 
		Identify practices among high-performing sellers and 
		share useful operational insights across the marketplace. 
        
	5. GEOGRAPHIC EXPANSION 
		Evaluate opportunities to strengthen marketplace
        coverage beyond the largest seller markets. 
        
	6. CUSTOMER SATISFACTION 
		Monitor review scores alongside delivery performance
		and category-level customer feedback. 
        
        -------------------------------------------------------------------- */
    
    
    
    
    
   
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
