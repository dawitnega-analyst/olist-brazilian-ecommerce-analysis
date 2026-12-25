### &#x09;	**Olist Brazilian E-Commerce Data Analysis**



1. #### **Project Overview**



This project analyzes the Olist Brazilian E-commerce Public Dataset using MySQL 8.0.

The objective is to investigate sales performance, customer purchasing behavior, product categories, payment method, delivery performance, customer satisfaction, seller performance, and geographic trends.

The project demonstrates practical SQL skills, including data cleaning, data quality assessment, exploratory data analysis (EDA), aggregations, joins, Common Table Expressions (CTEs), window functions, and business insight development.



#### **2. Business Objectives**



The analysis aims to answer the following questions:

* How did sales revenue and order volume change over time?
* Which product categories generate the most revenue?
* How frequently do customers make repeat purchases?
* Which payment methods are commonly used?
* How does delivery performance affect customer satisfaction?
* Which sellers contribute the most revenue?
* Which Brazilian states generate the most customer orders and revenue?



#### **3. Dataset**



**Source:** Olist Brazilian E-Commerce Public Dataset

The dataset contains information about orders, customers, products, sellers, payments, reviews, and geographic locations.

The project uses nine original source tables: 



|**Dataset table**|**Original records**|
|-|-|
|Orders|99,441|
|Products|32,951|
|Customers|99,441|
|Geolocation|1,000,163|
|Order Items|112,650|
|Order Payments|103,886|
|Sellers|3,095|
|Order Reviews|99,223|
|Category Translation|71|





#### **4. Tools and Technologies**



* **Database:** MySQL 8.0.46
* **SQL Environment:** MySQL Workbench
* **Language:** SQL



#### **5. Data Cleaning and Preparation**



Nine cleaned analytical tables were created while preserving the original source tables.

Key preparation steps included:

* Standardizing ZIP code prefixes.
* Converting invalid zero-date placeholders to NULL values.
* Replacing blank product categories with NULL values.
* Identifying and flagging zero-freight and zero-payment records.
* Preserving questionable geographic records for further investigation rather than deleting them without sufficient evidence.
* Validating source and cleaned table row counts.

**Validation result:** All nine cleaned tables passed row-count validation, confirming that their record counts matched their corresponding source tables.



#### **6. Exploratory Data Analysis**



The analysis covered eight areas:



1. **Sales Performance:** Monthly and annual revenue, order volume, and average order value.
2. **Product and Category Analysis:** Revenue contribution, average item prices, and category satisfaction.
3. **Customer Purchasing Behavior:** Distribution of customer order frequency.
4. **Payment Analysis:** Payment method usage, transaction values, and average payment amounts.
5. **Delivery Performance:** Actual versus estimated delivery time and delivery classification.
6. **Customer Satisfaction:** Review score distribution and relationship between delivery performance and customer reviews.
7. **Seller Performance:** Top sellers by revenue and revenue contribution of the ten sellers.
8. **Geographic Analysis:** Seller distribution, customer order, revenue, and average order value by Brazilian state.





#### **7. Key Business Findings**



**Sales Growth**

* Revenue increased by approximately 137.3% when comparing January-August 2018 with January-August 2017.
* Average order value was relatively stable between the available 2017 and 2018 periods.



**Customer Behavior**

* Approximately 96.88% of customers placed only one order during the observed dataset period.
* Repeat purchasing was relatively limited



**Product Categories**

* Health \& Beauty generated approximately R$1.25 million in product revenue.
* Watches \& Gifts generated approximately R$1.20 million.
* Bed, Bath \& Table generated approximately R$1.04 million.



**Payment Methods**

* Credit cards accounted for approximately 73.92% of payment records.
* Boleto accounted for approximately 19.04%.
* Credit cards represented the largest payment category by transaction value.



**Delivery Performance**

* Approximately 93.23% of eligible delivered orders arrived early or on the estimated delivery date.
* Approximately 6.77% arrived late.



**Customer Satisfaction**



* Orders delivered early or on time received an average review score of 4.29/5.
* Late deliveries received an average review score of 2.27/5.



**Seller Performance**

* The top 10 sellers contributed approximately 13.15% of the total seller revenue.



**Geographic Performance**

* Sao Paulo was the leading in customer orders and revenue.
* Sao Paulo also has the largest seller presence and seller revenue contribution.



#### **8. Business Recommendations**



Based on the findings:

1. Investigate the cause of late deliveries and identify opportunities to improve logistics reliability.
2. Develop customer retention strategies to encourage repeat purchases. 
3. Maintain and strengthen high-performing product categories.
4. Investigate lower-rated categories to identify potential product or service improvements.
5. Monitor seller performance and identify opportunities to support high-performing sellers.
6. Use geographic sales patterns to inform regional marketing and  operational decisions.



#### **9. Project Limitations**



* Customer purchasing behavior reflects the observed dataset period and should not be interpreted as lifetime customer retention.
* The 2016 and 2018 data cover partial calendar years. Year-over-year revenue growth therefore uses a January-August comparison.
* Review scored are associated with orders, not necessarily individual products. Category-level review analysis can therefore reflect the overall order experience.
* Geographic inconsistencies were identified and retained rather than automatically removed.



#### **10. Project Structure**



**What this section explains:**
- `README.md` – Project documentation.
- `olist_ecommerce_analysis.sql` – SQL queries and analysis.
- `Olist_Ecommerce_Dashboard.pbix` – Power BI dashboard.
- `results/` – Eight exported CSV files.
- `screenshots/` – Three dashboard screenshots.

#### **11. Power BI Dashboard**

### Sales Overview
![Sales Overview](screenshots/Sales_Overview.png.png)

### Customer & Delivery
![Customer & Delivery](screenshots/Customer_Delivery.png.png)

### Seller & Geography
![Seller & Geography](screenshots/Seller_Geography.png.png)


#### **12. Conclusion**



This project demonstrates how SQL can be used to transform raw e-commerce data into structured analytical datasets and actionable business insights.

The analysis highlights the relationship between delivery performance and customer satisfaction, identifies product categories and sellers, and reveals opportunities to improve customer retention and operational performance.



**Skills demonstrated:** Data Cleaning, Data Quality Assessment, SQL Joins, Aggregations, CTEs, Window Functions, Exploratory Data Analysis, and Business Analysis.











































