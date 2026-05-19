-- Create database
create database if not exists salesDataWalmart;

use salesDataWalmart;

-- Create table
CREATE TABLE IF NOT EXISTS sales(
	invoice_id VARCHAR(30) NOT NULL PRIMARY KEY,
    branch VARCHAR(5) NOT NULL,
    city VARCHAR(30) NOT NULL,
    customer_type VARCHAR(30) NOT NULL,
    gender VARCHAR(30) NOT NULL,
    product_line VARCHAR(100) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL,
    tax_pct FLOAT(6,4) NOT NULL,
    total DECIMAL(12, 4) NOT NULL,
    date DATETIME NOT NULL,
    time TIME NOT NULL,
    payment VARCHAR(15) NOT NULL,
    cogs DECIMAL(10,2) NOT NULL,
    gross_margin_pct FLOAT(11,9),
    gross_income DECIMAL(12, 4),
    rating FLOAT(2, 1)
);

select * from sales;

-- Add the time_of_day column
alter table sales add column time_of_day varchar(20);

update sales 
set time_of_day = 
	(case
		when `time` between '00:00:00' and '12:00:00' then 'Morning'
        when `time` between '12:01:00' and '16:00:00' then 'Afternoon'
        else 'Evening'
	end
    );
    

-- Add day_name column
select date, dayname(date)
from sales;

alter table sales add column day_name varchar(20);

update sales
set day_name = dayname(date);

-- Add month_name column
select date, monthname(date)
from sales;

alter table sales add column month_name varchar(20);

update sales
set month_name = monthname(date);


-- --------------------------------------------------------------------
-- ---------------------------- Generic ------------------------------
-- --------------------------------------------------------------------
-- How many unique cities does the data have?
select 
	distinct city
from sales;


-- In which city is each branch?
select 
	distinct city,
	branch
from sales;

-- --------------------------------------------------------------------
-- ---------------------------- Product -------------------------------
-- --------------------------------------------------------------------

-- How many unique product lines does the data have?
select
	distinct product_line
from sales;

-- What is the most selling product line
select 
	product_line, 
    sum(quantity) as qty
from sales
group by product_line
order by qty desc;

-- What is the total revenue by month
select
	month_name as month,
	sum(total) as revenue_by_month
from sales
group by month_name
order by revenue_by_month;

-- What month had the largest COGS?
select 
	month_name as month,
    sum(cogs) as cogs_by_month
from sales
group by month_name
order by cogs_by_month desc;

-- What product line had the largest revenue?
select 
	product_line,
    sum(total) as total_revenue
from sales
group by product_line
order by total_revenue desc;

-- What is the city with the largest revenue?
select 
	branch,
	city,
    sum(total) as revenue_by_city
from sales
group by city, branch
order by revenue_by_city desc;

-- What product line had the largest VAT?
select 
	product_line,
	AVG(tax_pct) as avg_tax
from sales
group by product_line
order by avg_tax desc;

-- Fetch each product line and add a column to those product 
-- line showing "Good", "Bad". Good if its greater than average sales

select
	product_line,
    case
		when avg(quantity) > 6 then 'Good'
        else 'Bad'
	end as remark
from sales
group by product_line;

-- Which branch sold more products than average product sold?
select 
	branch,
    sum(quantity) as qty
from sales
group by branch
having sum(quantity) > (select avg(quantity) from sales);

-- What is the most common product line by gender
select 
	gender,
	product_line,
    count(gender) as total_cnt
from sales
group by product_line, gender
order by total_cnt desc;

-- What is the average rating of each product line
select
	round(avg(rating), 2) as avg_rating,
    product_line
from sales
group by product_line
order by avg_rating desc;

-- --------------------------------------------------------------------
-- --------------------------------------------------------------------

-- --------------------------------------------------------------------
-- -------------------------- Customers -------------------------------
-- --------------------------------------------------------------------

-- How many unique customer types does the data have?
select 
	distinct customer_type
from sales;

-- How many unique payment methods does the data have?
select 
	distinct payment
from sales;

-- What is the most common customer type?
select 
	customer_type,
    count(customer_type) as cnt
from sales
group by customer_type
order by cnt desc;

-- Which customer type buys the most?
select 
	customer_type,
    count(*)
from sales
group by customer_type;

-- What is the gender of most of the customers?
select
	gender,
    count(gender) as gender_count
from sales
group by gender
order by gender_count desc;


-- What is the gender distribution per branch?
select
	gender,
    count(gender) as gender_count
from sales
where branch = 'C'
group by gender;

-- Which time of the day do customers give most ratings?
select 
	time_of_day,
    avg(rating) as avg_rating
from sales
group by time_of_day
order by avg_rating desc;

-- which time of the day do customers give most ratings per branch?
select
    time_of_day,
    avg(rating) as avg_rating
from sales
where branch = "a"
group by time_of_day
order by avg_rating desc;

-- branch a and c are doing well in ratings, branch b needs to do a 
-- little more to get better ratings.


-- which day fo the week has the best avg ratings?
select
    day_name,
    avg(rating) as avg_rating
from sales
group by day_name 
order by avg_rating desc;

-- mon, tue and friday are the top best days for good ratings
-- why is that the case, how many sales are made on these days?



-- which day of the week has the best average ratings per branch?
select 
    day_name,
    count(day_name) total_sales
from sales
where branch = "c"
group by day_name
order by total_sales desc;


-- --------------------------------------------------------------------
-- --------------------------------------------------------------------

-- --------------------------------------------------------------------
-- ---------------------------- sales ---------------------------------
-- --------------------------------------------------------------------

-- number of sales made in each time of the day per weekday 
select
    time_of_day,
    count(*) as total_sales
from sales
where day_name = "sunday"
group by time_of_day 
order by total_sales desc;

-- evenings experience most sales, the stores are 
-- filled during the evening hours

-- which of the customer types brings the most revenue?
select
    customer_type,
    sum(total) as total_revenue
from sales
group by customer_type
order by total_revenue;

-- which city has the largest tax/vat percent?
select
    city,
    round(avg(tax_pct), 2) as avg_tax_pct
from sales
group by city 
order by avg_tax_pct desc;

-- which customer type pays the most in vat?
select
    customer_type,
    avg(tax_pct) as total_tax
from sales
group by customer_type
order by total_tax;