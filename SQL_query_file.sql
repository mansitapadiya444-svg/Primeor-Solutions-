                                  -- TASK 1 :- Import Data into SQL

CREATE TABLE sales_orders (
    order_id        VARCHAR(30),
    order_date      DATE,
    ship_date       DATE,
    ship_mode       VARCHAR(20),
    customer_name   VARCHAR(100),
    segment         VARCHAR(20),
    state           VARCHAR(100),
    country         VARCHAR(100),
    market          VARCHAR(20),
    region          VARCHAR(30),
    product_id      VARCHAR(30),
    category        VARCHAR(30),
    sub_category    VARCHAR(30),
    product_name    VARCHAR(255),
    sales           INT,
    quantity        INT,
    discount        DECIMAL(4,3),
    profit          DECIMAL(10,2),  
    shipping_cost   DECIMAL(10,2),
    order_priority  VARCHAR(20),
    year            INT
);

SELECT * FROM Sales_orders;


                                       -- TASK 2 :- SQL Queries


-- 1. Top 10 profitable products

SELECT product_name, ROUND(SUM(profit),2) AS total_profit
FROM sales_orders
GROUP BY product_name
ORDER BY total_profit DESC LIMIT 10;



-- 2. Top 10 customers by sales

SELECT customer_name, SUM(sales) AS total_sales
FROM sales_orders WHERE customer_name <> 'Unknown'
GROUP BY customer_name 
ORDER BY total_sales DESC LIMIT 10;


-- 3. Region-wise total sales

SELECT region, SUM(sales) AS total_sales
FROM sales_orders 
GROUP BY region 
ORDER BY total_sales DESC;


-- 4.Category-wise average profit

SELECT Category, AVG(profit) AS Avg_profit
FROM Sales_orders 
GROUP BY Category
ORDER BY Avg_profit DESC;


-- 5. Highest discount category

SELECT category, ROUND(AVG(discount),4) AS avg_discount, 
MAX(discount) AS max_discount
FROM sales_orders
GROUP BY category 
ORDER BY avg_discount DESC;


-- 6. Orders with negative profit

SELECT order_id, order_date, customer_name, product_name, sales, discount, profit
FROM sales_orders 
WHERE profit < 0 
ORDER BY profit;


-- 7. Monthly sales trend

SELECT DATE_TRUNC('month', order_date)::date AS month, SUM(sales) AS total_sales
FROM sales_orders 
GROUP BY 1 
ORDER BY 1;


-- 8. Market-wise revenue analysis

SELECT market, SUM(sales) AS revenue,
       ROUND(100.0 * SUM(sales) / SUM(SUM(sales)) OVER (), 2) AS pct_of_total,
       ROUND(SUM(profit),2) AS total_profit
FROM sales_orders 
GROUP BY market 
ORDER BY revenue DESC;


-- 9. Top-performing sub-categories

SELECT sub_category, SUM(sales) AS total_sales, ROUND(SUM(profit),2) AS total_profit
FROM sales_orders
GROUP BY sub_category 
ORDER BY total_profit DESC;


-- 10. Ship mode usage analysis

SELECT ship_mode, COUNT(*) AS order_lines, COUNT(DISTINCT order_id) AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_usage,
       ROUND(AVG(shipping_cost),2) AS avg_shipping_cost
FROM sales_orders 
GROUP BY ship_mode
ORDER BY order_lines DESC;



                          -- TASK 3 :- Prepare short insights based on SQL analysis

-- Here are the three insights, each with the SQL that produces it, run against your sales_orders table.

-- 1. Which market generates the highest revenue?

SELECT market, SUM(sales) AS revenue,
       ROUND(100.0 * SUM(sales) / SUM(SUM(sales)) OVER (), 2) AS pct_of_total
FROM sales_orders
GROUP BY market
ORDER BY revenue DESC
LIMIT 1;

Insight: APAC is the top market with 3,588,534 in revenue, 28.4% of the total.
EU is second (23.3%) and US third (18.2%). Canada is the smallest at 0.5%.


-- 2. Which categories are least profitable?

SELECT category, SUM(sales) AS total_sales,
       ROUND(SUM(profit),2) AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM sales_orders
GROUP BY category
ORDER BY profit_margin_pct ASC;


Insight: Furniture is the least profitable category, with a margin of about 7%, roughly half that of the other two. 
Furniture sells almost as much as Technology (4.1M vs 4.7M) but makes less than half the profit. 
Two things explain this. Furniture has the highest average discount (16.8%), and its Tables sub-category loses money overall (-64,114, a -8.5% margin)


-- 3. Which shipping mode is most commonly used?

SELECT ship_mode, COUNT(*) AS order_lines,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_usage
FROM sales_orders
GROUP BY ship_mode
ORDER BY order_lines DESC
LIMIT 1;


Insight: Standard Class is the most used shipping mode, at 30,764 order lines (60% of all). 
It is also the cheapest, averaging 19.96 in shipping cost. 
Same Day is the least used (5.3%) and costs the most, at 42.96 on average.
