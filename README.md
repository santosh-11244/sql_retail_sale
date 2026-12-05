# Retail Sales Analysis SQL Project

## Project Overview

**Project Title**: Retail Sales Analysis  
**Level**: Beginner  
**Database**: `retail_sales_db`  
**Tools**: PostgreSQL, pgAdmin 4

This project demonstrates end-to-end SQL data analysis skills using a retail sales dataset. It covers setting up a PostgreSQL database, designing a schema, cleaning `NULL` values and data types, performing exploratory data analysis (EDA), and answering key business questions using SQL queries, Common Table Expressions (CTEs), and window functions.

---

## Objectives

1. **Database & Table Setup**: Create a dedicated PostgreSQL database (`retail_sales_db`) and import raw CSV sales records into the `retail_sales` table.
2. **Data Cleaning & Preparation**: Identify and handle missing (`NULL`) records, standardize column names (`quantity`), and verify column data types (`DATE`, `TIME`, `NUMERIC`).
3. **Exploratory Data Analysis (EDA)**: Explore overall transaction volume, unique customer counts, and product categories.
4. **Business Analysis & Reporting**: Write targeted SQL queries to uncover sales trends, customer purchasing behavior, peak shift hours, and top-performing months.

---

## Project Structure

### 1. Database & Table Setup

```sql
-- Create Database
CREATE DATABASE retail_sales_db;

-- Create Table
DROP TABLE IF EXISTS retail_sales;

CREATE TABLE retail_sales (
    transactions_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(15),
    age INT,
    category VARCHAR(25),
    quantity INT,
    price_per_unit NUMERIC(10, 2),
    cogs NUMERIC(10, 2),
    total_sale NUMERIC(10, 2)
);
```

### 2. Data Cleaning & Exploration

```sql
-- Check total record count
SELECT COUNT(*) AS total_records FROM retail_sales;

-- Check unique customer count
SELECT COUNT(DISTINCT customer_id) AS unique_customers FROM retail_sales;

-- Identify distinct product categories
SELECT DISTINCT category FROM retail_sales;

-- Check for NULL values across critical columns
SELECT * FROM retail_sales
WHERE transactions_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR gender IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;

-- Delete incomplete records with NULL values
DELETE FROM retail_sales
WHERE transactions_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR gender IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;
```

### 3. Business Key Problems & SQL Solutions

**Q.1 Retrieve all columns for sales made on `'2022-11-05'`**
```sql
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';
```

**Q.2 Retrieve all transactions where the category is `'Clothing'` and the quantity sold is `>= 4` in the month of `Nov-2022`**
```sql
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantity >= 4
  AND TO_CHAR(sale_date, 'YYYY-MM') = '2022-11';
```

**Q.3 Calculate the total sales (`total_sale`) and total orders for each category**
```sql
SELECT 
    category,
    SUM(total_sale) AS net_sale,
    COUNT(*) AS total_orders
FROM retail_sales
GROUP BY category;
```

**Q.4 Find the average age of customers who purchased items from the `'Beauty'` category**
```sql
SELECT 
    ROUND(AVG(age), 2) AS avg_age
FROM retail_sales
WHERE category = 'Beauty';
```

**Q.5 Find all transactions where `total_sale` is greater than `1000`**
```sql
SELECT *
FROM retail_sales
WHERE total_sale > 1000;
```

**Q.6 Find the total number of transactions (`transactions_id`) made by each gender in each category**
```sql
SELECT 
    category,
    gender,
    COUNT(transactions_id) AS total_transactions
FROM retail_sales
GROUP BY category, gender
ORDER BY category, gender;
```

**Q.7 Calculate the average sale for each month and find out the best-selling month in each year**
```sql
WITH monthly_avg_sales AS (
    SELECT 
        EXTRACT(YEAR FROM sale_date) AS sale_year,
        TO_CHAR(sale_date, 'Mon') AS sale_month,
        ROUND(AVG(total_sale), 2) AS avg_sale,
        RANK() OVER (
            PARTITION BY EXTRACT(YEAR FROM sale_date) 
            ORDER BY AVG(total_sale) DESC
        ) AS rn
    FROM retail_sales
    GROUP BY 
        EXTRACT(YEAR FROM sale_date),
        TO_CHAR(sale_date, 'Mon')
)
SELECT 
    sale_year,
    sale_month,
    avg_sale
FROM monthly_avg_sales
WHERE rn = 1
ORDER BY sale_year ASC;
```

**Q.8 Find the top 5 customers based on the highest total sales**
```sql
SELECT 
    customer_id,
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC
LIMIT 5;
```

**Q.9 Find the number of unique customers who purchased items from each category**
```sql
SELECT 
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category;
```

**Q.10 Create each shift and number of orders (Example: Morning <= 12, Afternoon between 13 & 17, Evening > 17)**
```sql
WITH hourly_sales AS (
    SELECT 
        *,
        CASE
            WHEN EXTRACT(HOUR FROM sale_time) <= 12 THEN 'Morning'
            WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 13 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)
SELECT 
    shift,
    COUNT(transactions_id) AS total_orders
FROM hourly_sales
GROUP BY shift
ORDER BY total_orders DESC;
```

---

## Key Findings & Insights

- **Customer Demographics**: Customers span diverse age groups across **Beauty**, **Clothing**, and **Electronics**, with the **Beauty** category showing an average customer age around 40.
- **High-Value Transactions**: Multiple transactions exceeded `1,000` in total sales, highlighting strong demand for premium-priced items.
- **Seasonal Sales Trends**: Monthly average sales fluctuate across the year, with **July 2022** (`541.34`) and **February 2023** (`535.53`) emerging as the top-performing months by average order value.
- **Peak Order Shifts**: Order volume varies significantly by time of day, with the **Evening** shift generating the highest number of customer orders compared to **Morning** and **Afternoon**.

---

## How to Use This Repository

1. **Clone the repository** to your local machine.
2. **Create the database and table** in PostgreSQL using the setup script in Section 1.
3. **Import the dataset** (`SQL - Retail Sales Analysis_utf.csv`) into the `retail_sales` table via pgAdmin 4 or `\copy`.
4. **Run the queries** in pgAdmin 4 or `psql` to reproduce the cleaning steps and business analysis results.
