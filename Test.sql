use classicmodels;

select * from customers;
select * from employees;

-- 1. Get all customers along with their sales representatives (employee name)
SELECT 
    c.customernumber,
    c.customerName,
    e.employeeNumber,
    e.lastName,
    e.FirstName,
    e.jobtitle
FROM
    customers c
        INNER JOIN
    employees e ON c.salesRepEmployeeNumber = e.employeenumber
WHERE
    e.jobtitle = 'Sales Rep';
    
-- 2. List all orders with customer names.

SELECT 
    c.customernumber,
    c.customername,
    o.ordernumber,
    o.orderdate,
    o.status
FROM
    customers c
        INNER JOIN
    orders o ON c.customernumber = o.customernumber;
    
--  3.Show all customers and their orders (including customers who never ordered).

SELECT 
    c.customernumber, c.customername, o.ordernumber, o.orderdate
FROM
    customers c
        left JOIN
    orders o ON c.customernumber = o.customernumber; 
    
-- 4. Show all orders and payments made (include orders with no payments)

SELECT 
    o.*, p.paymentdate, p.amount, p.checknumber
FROM
    orders o
        LEFT JOIN
    payments p ON o.customernumber = p.customernumber;
    
-- 5. List product names along with their product line.

select productname ,productline from products;

-- 6. Get all employees and their managers
    
SELECT 
    employeenumber, reportsto
FROM
    employees
GROUP BY employeenumber , reportsto;
    
-- 7. Show all customers and their payment details.

SELECT 
    c.customernumber,
    c.customername,
    p.checknumber,
    p.paymentdate,
    p.amount
FROM
    customers c
        LEFT JOIN
    payments p ON c.customernumber = p.customernumber;
    
-- 8. Display orders with order status and customer country

SELECT 
    o.ordernumber, o.orderdate, o.status, c.country
FROM
    orders o
        INNER JOIN
    customers c ON c.customernumber = o.customernumber;

-- 9. List all products that have been ordered (use orderdetails)

SELECT 
    p.productcode,
    p.productname,
    p.productline,
    o.ordernumber,
    o.quantityordered
FROM
    products p
        Inner JOIN
    orderdetails o ON p.productcode = o.productcode;
    
-- 10. Show product name, quantity ordered, and order date.

SELECT 
    p.productname, o.quantityordered, o1.orderdate
FROM
    products p
        INNER JOIN
    orderdetails o ON p.productcode = o.productcode
        INNER JOIN
    orders o1 ON o.ordernumber = o1.ordernumber;
    
select * from orders;

-- 11. Find customers who have never placed any orders.

SELECT 
    c.customernumber,
    c.customername,
    c.country,
    o.orderdate,
    o.ordernumber,
    o.status
FROM
    customers c
		left JOIN
    orders o ON c.customernumber = o.customernumber
WHERE
   o.ordernumber is Null; 
   
-- 12. Find products that were never ordered.

SELECT 
    p.productcode, p.productname, o.ordernumber, o.quantityordered
FROM
    products p
        left JOIN
    orderdetails o ON p.productcode = o.productcode where p.productcode is null;
    
-- 13. List employees who are not assigned to any customer.

SELECT 
    e.employeenumber,
    e.lastname,
    e.firstname,
    e.jobtitle
FROM
    employees e
        LEFT JOIN
    customers c ON e.employeenumber = c.salesrepemployeenumber
WHERE
    c.salesrepemployeenumber IS NULL;

-- 14. Get the total number of orders per customer.

SELECT 
    c.customernumber,
    c.customername,
    COUNT(o.ordernumber)
FROM
    customers c
        LEFT JOIN
    orders o ON c.customernumber = o.customernumber
GROUP BY c.customernumber,c.customername;

-- 15. Find customers who made more than 3 orders

SELECT 
    c.customernumber, c.customername, COUNT(o.ordernumber)
FROM
    customers c
        LEFT JOIN
    orders o ON c.customernumber = o.customernumber
GROUP BY c.customernumber , c.customername
HAVING COUNT(o.ordernumber) > 3;

-- 16. Get total sales (quantity × price) per order.

SELECT 
    ordernumber, sum(quantityordered * priceeach) AS total_sale
FROM
    orderdetails group by ordernumber ;
    
-- 17. Show the highest value order for each customer.

SELECT *
FROM (
    SELECT 
        o.customerNumber,
        o.orderNumber,
        SUM(od.quantityOrdered * od.priceEach) AS order_value,
        RANK() OVER (
            PARTITION BY o.customerNumber
            ORDER BY SUM(od.quantityOrdered * od.priceEach) DESC
        ) AS rnk
    FROM orders o
    JOIN orderdetails od 
        ON o.orderNumber = od.orderNumber
    GROUP BY 
        o.customerNumber, o.orderNumber
) t
WHERE rnk = 1;

-- 18. Find customers whose credit limit is above the average credit limit.

SELECT 
    customernumber, creditlimit
FROM
    customers
WHERE
    creditlimit > (SELECT 
            AVG(creditlimit)
        FROM
            customers);

-- 19. Find products with price greater than average product price

SELECT 
    productcode, productname, buyprice
FROM
    products
WHERE
    buyprice > (SELECT 
            AVG(buyprice)
        FROM
            products);
            
-- 20. List customers who have placed at least one order

SELECT 
    c.customername, c.customernumber, COUNT(o.ordernumber)
FROM
    customers c
        LEFT JOIN
    orders o ON c.customerNumber = o.customerNumber
GROUP BY c.customernumber , c.customername
HAVING COUNT(o.ordernumber) >= 1;

-- 21. Find employees who report to the same manager as employee 1056.

SELECT 
   employeenumber,lastname,firstname,reportsto
FROM
    employees
WHERE
    reportsto =
(select reportsto from employees where employeenumber = 1056);
    
select * from employees;

-- 22. Get products that belong to the same product line as 'Classic Cars'.

SELECT 
    productname, productcode, productline
FROM
    products
WHERE
    productline = 'Classic Cars';
    
-- 23. Find customers who have placed the maximum number of orders

SELECT 
    c.customernumber, c.customername, COUNT(o.ordernumber)
FROM
    customers c
        JOIN
    orders o ON c.customernumber = o.customernumber 
GROUP BY c.customernumber , c.customername order by count(o.ordernumber) desc limit 1;

-- in other way

select * from (select c.customernumber,c.customername,count(o.ordernumber) as total_orders, rank() over (order by count(o.ordernumber) desc) as rnk from customers c join orders o on c.customernumber = o.customernumber group by c.customernumber ,c.customername ) t where rnk = 1;

-- 24. Get the second highest credit limit among customers.

select * from (select customernumber,customername,creditlimit, rank() over (order by creditlimit desc) as rnk from customers ) c where rnk = 2;

-- 25. Find orders with total amount greater than average order value.

select * from (select sum(quantityordered * priceeach) as total_amount from orderdetails group by ordernumber) t where total_amount > (select avg(total_ord) from (select sum(quantityordered * priceeach) as total_ord from orderdetails group by ordernumber) avg_tab );


-- smaller version 
select sum(quantityordered * priceeach) as total_amount from orderdetails group by ordernumber; -- total_amount of each
select avg(total_ord) from (select sum(quantityordered * priceeach) as total_ord from orderdetails group by ordernumber) avg_tab; -- average of the total amount

select * from (select sum(quantityordered * priceeach) as total_amount from orderdetails group by ordernumber) t where total_amount > (select avg(total_ord) from (select sum(quantityordered * priceeach) as total_ord from orderdetails group by ordernumber) avg_tab);


-- 26. List customers who never made a payment.

SELECT 
    c.customername, c.customernumber, p.checknumber
FROM
    customers c
        LEFT JOIN
    payments p ON c.customernumber = p.customernumber
WHERE
    p.customernumber IS NULL;
    
-- 27. Find products that have higher price than ALL products in a specific product line

select * from (select productcode, productname,productline,
max(buyprice) over (partition by productline) as total, rank()  over (partition by productline order by buyprice desc) as price_rank from products) tp where price_rank = 1 ;

-- or 

SELECT 
    productcode, productname, productline, buyprice
FROM
    products
WHERE
    buyprice > (SELECT 
            MAX(buyprice)
        FROM
            products
        WHERE
            productline = 'Classic cars');


select * from products;
    
    
-- 28. Find customers who made payments greater than the average payment.
SELECT 
    c.customernumber, c.customername, p.amount
FROM
    customers c
        LEFT JOIN
    payments p ON c.customernumber = p.customernumber
WHERE
    p.amount > (SELECT 
            AVG(amount)
        FROM
            payments);
            
-- 29. Rank customers based on their credit limit (highest first).

select * from (select customernumber,customername, rank() over (order by creditlimit desc) as rnk from customers) p where rnk =1;

select * from customers;

-- 30. Assign dense rank to products based on buy price

select productcode,productname,productline, dense_rank() over (order by buyprice) as price_rank from products ;

-- 31. Rank employees based on number of customers assigned

select e.employeenumber,e.lastname,e.firstname,count(c.customernumber) as total_customers , rank() over (order by count(customernumber) desc) as rnk
from employees e join customers c on e.employeeNumber = c.salesRepEmployeeNumber group by e.employeenumber,e.lastname,e.firstname;

-- 32. Find top 3 customers with highest total payments.

SELECT 
    p.customernumber,
    SUM(p.amount) AS total_payments,
    c.customername
FROM
    customers c
        JOIN
    payments p ON c.customernumber = p.customernumber
GROUP BY c.customernumber , c.customername
ORDER BY total_payments DESC
LIMIT 3;

-- 33. Find the second highest payment using window functions.

SELECT 
    p.customernumber,
    SUM(p.amount) AS total_payments,
    c.customername
FROM
    customers c
        JOIN
    payments p ON c.customernumber = p.customernumber
GROUP BY c.customernumber , c.customername
ORDER BY total_payments DESC
LIMIT 1 offset 1;

select * from (select p.customernumber,
    SUM(p.amount) AS total_payments, dense_rank() over (order by sum(p.amount) desc) as rnk,
    c.customername
FROM
    customers c
        JOIN
    payments p ON c.customernumber = p.customernumber
GROUP BY c.customernumber , c.customername) t where rnk = 2;

-- 34. Divide customers into 4 groups based on credit limit using NTILE.

select customernumber,customername,creditlimit ,ntile(4) over (order by creditlimit desc) as buckts from customers;

-- 35. Divide orders into 5 buckets based on total order value

select o.ordernumber ,o.orderdate,sum(o1.quantityordered * o1.priceeach) as total_amount,o.status,ntile(5) over (order by sum(o1.quantityordered * o1.priceeach) ) as buckts from orders o join orderdetails o1 on o.ordernumber = o1.ordernumber group by o.ordernumber,o.orderdate ;


-- 36. Assign quartiles to products based on price. 

select productCode,productname,sum(quantityinstock * buyprice) as total_price ,ntile(4) over (order by sum(quantityinstock * buyprice) ) as buckts from products group by productCode,productname;

-- 37. Find top 25% customers based on total payments.

select * from ( select c.customernumber ,sum(p.amount) ,ntile(4) over (order by sum(p.amount) desc) as bucket from customers c join payments p on c.customernumber = p.customernumber group by c.customernumber) t where bucket = 1;

-- 38. For each customer, show total orders, total payment, and rank based on total payment.

 select  c.customernumber , count(distinct o.ordernumber) as number_count, sum( distinct p.amount) as total_amount , rank() over (order by sum(distinct p.amount) desc) as rank_amount from customers c left join payments p  on c.customernumber = p.customernumber left join orders o on c.customernumber = o.customernumber group by c.customernumber;
 
 -- 39. Find the most valuable customer in each country.
 
select * from (select c.customernumber ,sum(p.amount) as total_value ,c.country, rank() over (partition by c.country order by sum(p.amount) desc) as rnk from customers c left join payments p on c.customernumber = p.customernumber group by c.customernumber, c.country) tp where rnk = 1;

-- 40. For each product line, find top 2 most expensive products

select * from (select productcode,productline, sum(quantityinstock * buyprice) as total_price, rank() over (partition by productline order by sum(quantityinstock * buyprice) desc) as rnk from products group by productline,productcode) tp where rnk <= 2;

-- 41. Find customers whose total payments are in top 10%.

select * from (select customernumber,sum(amount), ntile(10) over (order by sum(amount) desc) as bucket from payments group by customernumber) tp where bucket = 1;

-- 42. Find employees managing customers with highest total sales.

select * from (select c.customernumber,c.salesRepEmployeeNumber,sum(p.amount) as total_amount, rank() over (order by sum(p.amount) desc) as rnk from customers c join payments p on c.customernumber = p.customernumber group by c.salesRepEmployeeNumber,c.customernumber ) tp where rnk = 1;


-- 43. Get running total of payments for each customer (window function).

select customernumber,paymentdate,amount,sum(amount) over (partition by customernumber order by paymentdate ) as running_date from payments ;

-- 44. Find customers whose payment is above their country average

select * from (select p.customernumber,c.country ,sum(p.amount) as total_payments ,avg(sum(p.amount)) over (partition by c.country ) as country_average from customers c join payments p on c.customernumber = p.customernumber group by c.customernumber ,c.country) tp where total_payments > country_average;

-- 45. For each order, assign rank based on order value within that customer

select * from (select o.customerNumber ,o.ordernumber,sum(o1.quantityOrdered * o1.priceEach) as total_amount, dense_rank() over (partition by o.customerNumber order by sum(o1.quantityOrdered * o1.priceEach) desc) as rank_orders from orders o join orderdetails o1 on o.ordernumber = o1.ordernumber group by o.ordernumber,o.customerNumber ) tp;

