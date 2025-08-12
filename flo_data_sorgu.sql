-- 1. Create a database named Customers and a table named FLO that will contain the variables in the given dataset.
Create database customers 

--  2. Write a query to show how many different customers have made purchases.
SELECT 
	COUNT (DISTINCT (master_id)) DISTINCT_KISI_SAYISI
FROM flo_data;

SELECT * FROM dbo.flo_data;
-- 3. Write a query to get the total number of purchases and total revenue.

select
	sum (order_num_total_ever_offline+ order_num_total_ever_online) as toplam_siparis_sayisi,
	round (sum (customer_value_total_ever_offline+customer_value_total_ever_online),2) as toplam_ciro
from flo_data;

--  4. Write a query to get the average revenue per purchase.
SELECT 
    ROUND(
        SUM(customer_value_total_ever_offline + customer_value_total_ever_online) 
        / 
        SUM(order_num_total_ever_offline + order_num_total_ever_online),
        2
    ) AS average_revenue
FROM dbo.flo_data;

--5. Based on the last_order_channel, write a query to get the total revenue and number of purchases made through each channel.
select 
    last_order_channel as last_order_channel,
    SUM(customer_value_total_ever_offline + customer_value_total_ever_online) as total_revenue,
    SUM(order_num_total_ever_offline + order_num_total_ever_online) as total_order_number
FROM dbo.flo_data
group by last_order_channel

-- 6. Write a query to get the total revenue broken down by store type.

select 
store_type as store_type,
round (SUM(customer_value_total_ever_offline + customer_value_total_ever_online),2 ) as total_revenue
from dbo.flo_data
group by store_type;

-- 7. Write a query to get the number of purchases broken down by year (use the year of the customer’s first_order_date as the basis).

select 
year (first_order_date) as years,
 SUM(order_num_total_ever_offline + order_num_total_ever_online) as order_numbers
from customers.dbo.flo_data
group by year (first_order_date)
order by 2 desc

-- 8. Based on the last_order_channel, write a query to calculate the average revenue per purchase.
select 
    last_order_channel as last_order_channel,
    round (SUM(customer_value_total_ever_offline + customer_value_total_ever_online),2) as total_revenue,
    SUM(order_num_total_ever_offline + order_num_total_ever_online) as order_numbers,
    round (SUM(customer_value_total_ever_offline + customer_value_total_ever_online)/ SUM(order_num_total_ever_offline + order_num_total_ever_online) ,2) as avg_order_value
FROM flo_data
group by last_order_channel;

--  9. Write a query to get the most popular category in the last 12 months.
Select 
    interested_in_categories_12,
    count (*) Frequency_Info
from flo_data
group by interested_in_categories_12
order by 2 desc;

-- 10. Write a query to get the most preferred store_type.

select top 1 
    store_type,
    count (*) Frequency_Info
from flo_data
group by store_type
order by 2 desc;
--11. Based on the last_order_channel, write a query to get the most popular category and the total amount of purchases made in that category.
Select distinct last_order_channel,
(select top 1 
        interested_in_categories_12
from flo_data 
where last_order_channel= flo.last_order_channel
group by interested_in_categories_12
order by sum (order_num_total_ever_online + order_num_total_ever_offline) desc
) as category,
(select top 1
    sum (order_num_total_ever_online + order_num_total_ever_offline)
    from flo_data
    where last_order_channel= flo.last_order_channel
group by interested_in_categories_12
order by sum (order_num_total_ever_online + order_num_total_ever_offline) desc
) as trade_number
from flo_data as flo;
--  12. Write a query to get the ID of the customer who has made the most purchases. 

select top 1
    master_id
from customers.dbo.flo_data
group by master_id
order by sum ( customer_value_total_ever_offline + customer_value_total_ever_online) desc

-- 13. Write a query to get the average revenue per purchase and the average number of days between purchases (purchase frequency) for the customer who has made the most purchases.
 select *,
    round( (flo.total_revenue /flo.total_orders),2) avg_order
from 
    ( select top 1
        master_id, 
        sum ( customer_value_total_ever_offline + customer_value_total_ever_online) as total_revenue,
        sum (order_num_total_ever_online + order_num_total_ever_offline) as total_orders
      from customers.dbo.flo_data
      group by master_id
order by total_orders desc) as flo

-- 14. Write a query to get the average number of days between purchases (purchase frequency) for the top 100 customers based on total revenue.
select 
flo.master_id,
flo.total_revenue,
flo.total_orders,

round ( ( flo.total_revenue / flo.total_orders),2) as person_average,
datediff (day, first_order_date,last_order_date) as First_Last_Diff, 
round((datediff (day, first_order_date,last_order_date)/ flo.total_orders),1) as avg_day
from 
(select top 100
master_id,
first_order_date,
last_order_date,
 sum ( customer_value_total_ever_offline + customer_value_total_ever_online) as total_revenue,
 sum (order_num_total_ever_online + order_num_total_ever_offline) as total_orders
 from customers.dbo.flo_data
      group by master_id, first_order_date, last_order_date
order by total_orders desc) as flo;

-- 15. Based on the last_order_channel, write a query to get the customer who has made the most purchases
select distinct last_order_channel,
(select top 1
master_id
from flo_data where last_order_channel= flo.last_order_channel
group by master_id
order by sum ( customer_value_total_ever_offline + customer_value_total_ever_online) desc
) as Top_Spender,

(select top 1
    sum ( customer_value_total_ever_offline + customer_value_total_ever_online)
from flo_data where last_order_channel= flo.last_order_channel
group by master_id
order by sum ( customer_value_total_ever_offline + customer_value_total_ever_online) desc
) as revenue
from customers.dbo.flo_data as flo;
--16. Write a query to get the ID of the customer(s) who made the last purchase(s). (If there are multiple IDs with purchases on the latest date, include them all.)
select master_id,
last_order_date
from customers.dbo.flo_data
where last_order_date= ( select max (last_order_date)
                        from customers.dbo.flo_data)
