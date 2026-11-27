create database coffee_shop
use coffee_shop

drop database coffee_shop

CREATE TABLE coffee_sales (
    transaction_id INT,
    transaction_date DATE,
    transaction_time TIME,
    transaction_qty INT,
    store_id INT,
    store_location VARCHAR(50),
    product_id INT,
    unit_price DECIMAL(10,2),
    product_category VARCHAR(100),
    product_type VARCHAR(100),
    product_detail VARCHAR(150)
);

select * from coffee_sales
select count(*) from coffee_sales

-- Business Questions:

-- 1. How much revenue are we generating?
select sum(transaction_qty*unit_price) as sales
from coffee_sales

ALTER TABLE coffee_sales
ADD column sales DECIMAL(10,2);

update coffee_sales
SET sales = transaction_qty * unit_price;

select sum(sales) as revenue from coffee_sales

-- 2. How many transactions/orders did we receive?
SELECT COUNT(DISTINCT transaction_id) AS total_orders
FROM coffee_sales;

select * from coffee_sales 
-- Q3. How many products/units did we sell?
select sum(transaction_qty) from coffee_sales

-- Q4. What is our average transaction value?
select round(sum(sales) / COUNT(DISTINCT transaction_id),2) as average_value from coffee_sales 

-- Q5. Which product generates the most revenue?
select * from coffee_sales 
select round(sum(sales),2), product_detail from coffee_sales 
group by product_detail order by sum(sales) desc limit 1

-- Q6: Which categories generate the most revenue?
select round(sum(sales),0), product_category from coffee_sales 
group by product_category order by sum(sales) desc limit 5 

-- Q7. Which products have the highest sales volume?
select  product_detail,sum(transaction_qty) as units_sold from coffee_sales 
group by product_detail order by units_sold  desc 

-- Q8. What are our top 10 products by revenue?
select product_detail, sum(sales) as rev_per_prod from coffee_sales 
group by product_detail order by rev_per_prod desc limit 10

-- Q9. Which store/location generates the most revenue?
select store_location, sum(sales) as total_per_location from coffee_sales 
group by store_location order by total_per_location desc

-- Q10. Which store sold the most units?
select store_location, sum(transaction_qty) as units_sold from coffee_sales 
group by store_location order by units_sold DESC;

-- Q11. What is the average transaction value by store?

select store_location, round( sum(sales)/count(distinct transaction_id),2) as total from coffee_sales
group by store_location order by total desc 

-- Q12. What is our monthly revenue?

SELECT sum(sales),  DATE_FORMAT(transaction_date, '%Y-%m') as month from coffee_sales
group by month order by month

-- Q13. Which month generated the highest revenue?
SELECT sum(sales),  DATE_FORMAT(transaction_date, '%Y-%m') as month from coffee_sales
group by month order by sum(sales)

-- Q14. What time of day are we busiest?
select count(transaction_qty), (select 
case 
WHEN transaction_time BETWEEN '7:00:00' AND '11:00:00' THEN 'Morning'
WHEN transaction_time BETWEEN '11:00:01' AND '16:00:00' THEN 'Afternoon'
WHEN transaction_time BETWEEN '16:00:01' AND '20:00:00' THEN 'Evening'
else 'Night'
end) as time_period
from coffee_sales
group by time_period order by count(transaction_qty) desc

-- Q15. Which day of the week generates the most revenue?

select dayname(transaction_date) as day_of_week, round(sum(sales),2) as rev from coffee_sales 
group by day_of_week order by rev desc limit 1

-- Q16. Which store + product category combination generates the most revenue?

select store_location, product_category, sum(sales) as revenue  from coffee_sales 
group by store_location, product_category order by revenue desc limit 1

-- Q17. What are the top 5 products in each store?

with product_sales as (select store_location, product_detail, sum(sales) as total_rev from coffee_sales 
group by store_location, product_detail), 
ranked_product as (select store_location, product_detail, total_rev, rank() over(
partition by store_location order by total_rev desc) as product_rnk from product_sales)
select store_location, product_detail, total_rev, product_rnk from ranked_product
where product_rnk <= 5 order by store_location,  product_rnk 


-- Q19. Which hours have high transaction volume and which hours are slow?
select hour(transaction_time) as hour, count(distinct transaction_id) as total_orders
from coffee_sales 
group by hour order by total_orders DESC
