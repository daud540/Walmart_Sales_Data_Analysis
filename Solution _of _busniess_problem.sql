Select * from walmart;

SELECT COUNT(*) FROM walmart;



-- Q.1 Find different payment method and number of transactions, number of qty sold



SELECT 
	 payment_method,
	 COUNT(*) as no_payments,
	 SUM(quantity) as no_qty_sold
FROM walmart
GROUP BY payment_method






-- Q.2 Identify the highest-rated category in each branch, displaying the branch, category,AVG RATING



SELECT * 
FROM
(	SELECT 
		branch,
		category,
		AVG(rating) as avg_rating,
		RANK() OVER(PARTITION BY branch ORDER BY AVG(rating) DESC) as rank
	FROM walmart
	GROUP BY 1, 2
)
WHERE rank = 1






-- Q.3 Identify the busiest day for each branch based on the number of transactions

SELECT * 
FROM
	(SELECT 
		branch,
		TO_CHAR(TO_DATE(date, 'DD/MM/YY'), 'Day') as day_name,
		COUNT(*) as no_transactions,
		RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) as rank
	FROM walmart
	GROUP BY 1, 2
	)
WHERE rank = 1








-- Q.4 Calculate the total quantity of items sold per payment method. List payment_method and total_quantity.

SELECT 
	 payment_method,
	 -- COUNT(*) as no_payments,
	 SUM(quantity) as no_qty_sold
FROM walmart
GROUP BY payment_method






-- Q.5 Determine the average, minimum, and maximum rating of category for each city.



SELECT 
	city,
	category,
	MIN(rating) as min_rating,
	MAX(rating) as max_rating,
	AVG(rating) as avg_rating
FROM walmart
GROUP BY 1, 2





-- Q.6 Calculate the total profit for each category by considering total_profit as (unit_price * quantity * profit_margin). 

SELECT 
	category,
	SUM(total) as total_revenue,
	SUM(total * profit_margin) as profit
FROM walmart
GROUP BY 1




-- Q.7 Determine the most common payment method for each Branch. 



WITH cte 
AS
(SELECT 
	branch,
	payment_method,
	COUNT(*) as total_trans,
	RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) as rank
FROM walmart
GROUP BY 1, 2
)
SELECT *
FROM cte
WHERE rank = 1






-- Q.8 Categorize sales into 3 group MORNING, AFTERNOON, EVENING find out each of the shift and number of invoices.


SELECT
	branch,
CASE 
		WHEN EXTRACT(HOUR FROM(time::time)) < 12 THEN 'Morning'
		WHEN EXTRACT(HOUR FROM(time::time)) BETWEEN 12 AND 17 THEN 'Afternoon'
		ELSE 'Evening'
	END day_time,
	COUNT(*)
FROM walmart
GROUP BY 1, 2
ORDER BY 1, 3 DESC




-- Q.9 Identify 5 branch with highest decrese ratio in revevenue compare to last year(current year 2023 and last year 2022)


with revenue_2022
AS
(   
   select
         branch,
		 Sum(total) as revenue
	from walmart
    where extract(year from to_date(date,'DD/MM/YY')) = 2022       
    group by 1
  
),

revenue_2023
AS
(

   select
         branch,
		 Sum(total) as revenue
	from walmart
    where extract(year from to_date(date,'DD/MM/YY')) = 2023      
    group by 1
  
)




Select 
      ls.branch,
	  ls.revenue as  last_year_revenue,
	  cs.revenue as current_year_revenue,
      round(
	  (ls.revenue - cs.revenue)::numeric/
	  ls.revenue::numeric * 100,
	  2) as rev_dec_ratio
from revenue_2022 as ls
join revenue_2023 as cs
on ls.branch = cs.branch






















