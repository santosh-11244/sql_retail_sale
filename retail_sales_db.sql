DROP TABLE IF EXISTS retail_sales;

CREATE TABLE retail_sales (
    transactions_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(15),
    age INT,
    category VARCHAR(25),
    quantiy INT,
    price_per_unit NUMERIC(10, 2),
    cogs NUMERIC(10, 2),
    total_sale NUMERIC(10, 2)
);
select * from retail_sales;







---- Retail Sales Analysis Project
 select * from retail_sales
 limit 10

select 
 	count(*)
from retail_sales;
-----CHECKING NULL
select * from retail_sales
where transactions_id is null

select * from retail_sales
where 
	sale_date is null
	or 	sale_time is null
	or transactions_id is null
	or customer_id is null
	or age is null
	or category is null
	or quantity is null
	or price_per_unit is null
	or cogs is null
	or total_sale is null


ALTER TABLE retail_sales
RENAME COLUMN quantiy TO quantity;

delete from retail_sales
where 
	sale_date is null
	or 	sale_time is null
	or transactions_id is null
	or customer_id is null
	or age is null
	or category is null
	or quantity is null
	or price_per_unit is null
	or cogs is null
	or total_sale is null

select * from retail_sales

--- BUSINESS QUESTIONS

---- How many sale we have?
 select count(*) as total_sales from retail_sales;
 ---- Select Distinct(unique) customers?

select count(distinct customer_id)
from retail_sales;

--- How many unique category?
select count(distinct category)
from retail_sales;

----Business Key Problems and Answers
-- Data Analysis & Business Key Problems & Answers

-- Q.1 Retrieve all columns for sales made on '2022-11-05'
-- Q.2 Retrieve transactions where category is 'Clothing' and quantity sold > 4 in Nov-2022
-- Q.3 Calculate total sales for each category
-- Q.4 Find average age of customers purchasing from the 'Beauty' category
-- Q.5 Find all transactions where total_sale > 1000
-- Q.6 Find total number of transactions (transaction_id) by gender in each category
-- Q.7 Calculate average sale for each month and find the best-selling month in each year
-- Q.8 Find the top 5 customers based on highest total sales
-- Q.9 Find the number of unique customers who purchased items from each category
-- Q.10 Create shifts and count number of orders (e.g., Morning <= 12, Afternoon 12-17, Evening > 17)

1)
select * 
from retail_sales
where sale_date ='11-05-2022'

ALTER TABLE retail_sales
ALTER COLUMN sale_date TYPE DATE('yyyy-mm-dd')
USING TO_DATE(sale_date, 'MM-DD-YYYY');
commit;
ALTER TABLE retail_sales
ALTER COLUMN sale_date TYPE DATE
USING sale_date::DATE;


2)
select * 
from retail_sales
where category ='Clothing' and quantity>=2
 and 
 TO_CHAR(sale_date,'yyyy-Mmm')= '2022-Nov'
-- Q.2 Retrieve transactions where category is 'Clothing' and quantity sold > 4 in Nov-2022

SELECT * 
FROM retail_sales
WHERE category = 'Clothing' 
  AND quantity >= 2
  AND TO_CHAR(sale_date, 'Mon-yyyy') = 'Nov-2022';

  -- Q.3 Calculate total sales for each category
select category, sum(total_sale) as total_sales
	from retail_sales
	group by category
	order by total_sales desc

	-- Q.4 Find average age of customers purchasing from the 'Beauty' category
select category, round(avg(total_sale),2) as avg_sales
	from
	retail_sales
	where category = 'Beauty'
	group by 1

-- Q.5 Find all transactions where total_sale > 1000
select * from retail_sales
where total_sale>1000

-- Q.6 Find total number of transactions (transaction_id) by gender in each category
select category, gender, count(transactions_id) as total_transactions
from
	retail_sales
group by category,gender
order by category

---CHECKING CTE
WITH category_gender_counts AS (
    SELECT 
        category,
        gender,
        COUNT(transactions_id) AS total_transactions,
        ROW_NUMBER() OVER (
            PARTITION BY category 
            ORDER BY CASE WHEN gender = 'Male' THEN 1 ELSE 2 END
        ) AS rn
    FROM retail_sales
    GROUP BY category, gender
)
SELECT * FROM category_gender_counts;


WITH category_gender_counts AS (
    SELECT 
        category,
        gender,
        COUNT(transactions_id) AS total_transactions,
        ROW_NUMBER() OVER (
            PARTITION BY category 
            ORDER BY CASE WHEN gender = 'Male' THEN 1 
			ELSE 2 
		END
        ) AS rn
    FROM retail_sales
    GROUP BY category, gender
)
SELECT 
    CASE WHEN rn = 1 THEN category
	ELSE '' 
	END AS category_display,
    gender,
    total_transactions
FROM category_gender_counts
ORDER BY 
    category ASC,
    rn ASC;

	-- Q.7 Calculate average sale for each month and find the best-selling month in each year



SELECT 
    EXTRACT(YEAR FROM sale_date) AS sale_year,
    to_char(sale_date,'Mon') AS sale_month,
    round(AVG(total_sale),2) avg_sale
FROM retail_sales
GROUP BY sale_year, sale_month
ORDER BY sale_year, avg_sale DESC;

------------------------------
WITH monthly_avg_sales AS (
    SELECT 
        EXTRACT(YEAR FROM sale_date) AS sale_year,
        TO_CHAR(sale_date, 'Mon') AS sale_month,
        ROUND(AVG(total_sale), 2) AS avg_sale,
        ROW_NUMBER() OVER (
            PARTITION BY EXTRACT(YEAR FROM sale_date) 
            ORDER BY AVG(total_sale) DESC
        ) AS rn
    FROM retail_sales
    GROUP BY 
        EXTRACT(YEAR FROM sale_date),
        TO_CHAR(sale_date, 'Mon')
)
SELECT 
    CASE WHEN rn = 1 THEN cast(sale_year as text) ELSE '' END AS year_display,
    sale_month,
    avg_sale
FROM monthly_avg_sales
ORDER BY 
    sale_year ASC,
    avg_sale DESC;

----CASTING(Changing Type of a Column)
---cast(year as text) or year::text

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
WHERE rn = 1 --- for N th higest/lowest use(rn = N)
ORDER BY sale_year ASC;

-- Q.8 Find the top 5 customers based on highest total sales





delete from retail_sales where customer_id=123
select count(distinct customer_id)
from retail_sales;


with x as(
	select 
		customer_id, 
		count(customer_id) as num_transactions, 
		sum(total_sale)
	from retail_sales
	group by customer_id 
	order by num_transactions desc
)
select * from x;

WITH x AS (
    SELECT 
        customer_id, 
        COUNT(customer_id) AS num_transactions, 
        SUM(total_sale) AS total_sales,
        percent_RANK() OVER (ORDER BY COUNT(customer_id) DESC) AS rnk
    FROM retail_sales
    GROUP BY customer_id
)
SELECT * from x
    customer_id, 
    num_transactions, 
    total_sales
FROM x 
WHERE rnk = 1
ORDER BY total_sales DESC;

-- Q.9 Find the number of unique customers who purchased items from each category
select 
	category, distinct(customer_id as unique_customers
from retail_sales
group by customer_id,category
order by customer_id, category

SELECT 
    customer_id
FROM retail_sales
GROUP BY customer_id
HAVING COUNT(DISTINCT category) = (
    SELECT COUNT(DISTINCT category) FROM retail_sales
)
ORDER BY customer_id;

SELECT 
    customer_id
FROM retail_sales
GROUP BY customer_id
HAVING COUNT(DISTINCT category)=3



-- Q.10 Create shifts and count number of orders (e.g., Morning <= 12, Afternoon 12-17, Evening > 17)

with hourly_sales as(
	select *,
		case
			when extract(hour from sale_time) <= 12 then 'Morning'
			when extract(hour from sale_time) between 13 and 17 then 'Afternoon'
			else 'Evening'
		end as shift
	from retail_sales
) 
	select 
		shift, 
		count(transactions_id) as total_orders
	from hourly_sales
	group by shift
	order by total_orders desc;