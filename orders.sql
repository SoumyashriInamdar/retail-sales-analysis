# CREATE DATABASE ORDERS;

select * from orders;

#find top 10 highest reveue generating products 
select product_id,sum(sale_price) as sales
from orders
group by product_id
order by sales desc
limit 10;

#find top 5 highest selling products in each region
with product_sales AS(
select region, product_id,sum(sale_price) as total_sales,
	row_number() over(
		partition by region
        order by sum(sale_price) desc
        ) as rn
from orders
group by region,product_id
)

select region, product_id, total_sales from product_sales
where rn<=5
order by region,total_sales desc;   

#find month over month growth comparison for 2022 and 2023 sales eg : jan 2022 vs jan 2023
SELECT
    MONTH(order_date) AS month_no,
    MONTHNAME(order_date) AS month_name,
    SUM(CASE WHEN YEAR(order_date) = 2022 THEN sale_price ELSE 0 END) AS sales_2022,
    SUM(CASE WHEN YEAR(order_date) = 2023 THEN sale_price ELSE 0 END) AS sales_2023
FROM orders
WHERE YEAR(order_date) IN (2022, 2023)
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY MONTH(order_date);     

#for each category which month had highest sales 
WITH monthly_sales AS (
    SELECT
        category,
        MONTHNAME(order_date) AS month_name,
        MONTH(order_date) AS month_no,
        SUM(sale_price) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY SUM(sale_price) DESC
        ) AS rn
    FROM orders
    GROUP BY category, MONTH(order_date), MONTHNAME(order_date)
)

SELECT
    category,
    month_name,
    total_sales
FROM monthly_sales
WHERE rn = 1;
#which sub category had highest growth by profit in 2023 compare to 2022

SELECT
    sub_category,
    SUM(CASE WHEN YEAR(order_date) = 2022 THEN profit ELSE 0 END) AS profit_2022,
    SUM(CASE WHEN YEAR(order_date) = 2023 THEN profit ELSE 0 END) AS profit_2023,
    SUM(CASE WHEN YEAR(order_date) = 2023 THEN profit ELSE 0 END) -
    SUM(CASE WHEN YEAR(order_date) = 2022 THEN profit ELSE 0 END) AS profit_growth
FROM orders
GROUP BY sub_category
ORDER BY profit_growth DESC
LIMIT 1;