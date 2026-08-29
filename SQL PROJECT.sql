create database amazon;
select* from amazon.customers;
                                   -- DATA MODELING AND BASIC QUERIES --
-- TASK1: ER DIAGRAM

-- TASK2: IDENTIFY PRIMARY KEY AND FOREIGN KEY


-- TASK3(1): RETRIVE ALL CUSTOMERS FROM A SPECIFIC CITY 
select*from amazon.customers
where city="East Tom";

-- TASK3(2): FETCH ALL PRODUCTS UNDER FRUITS CATEGORY
select ProductName from amazon.products
where Category="Fruits";

                                                     -- DDL AND CONSTRAINTS --

-- TASK4 WRITE DDL STATESMENTS TO RECREATE THE CUSTOMERS TABLE WITH THE FOLLOWING CONSTRAINS 
-- TASK4(1) CUSTOMERID AS THE PRIMARY KEY
-- TASK4(2) ENSURE AGE CANNOT BE NULL MUST BE GREATER THAN 18
-- TASK4(3) ADD UNIQUE CONSTRAINT FOR NAME

select*from amazon.customers
where age is not null or age>18;

alter table amazon.customers
modify name varchar(50) unique;


                                                    -- DATA MANIPULATION LANGUAGE --
-- TASK5: INSERT 3 NEW ROWS INTO THE PRODUCT TABLE USING INSERT STATEMENT
insert into amazon.products (ProductID,ProductName,Category,SubCategory,PricePerUnit,StockQuantity,SupplierID) values
(0001,"Dairy Day","Chocolate","Sub-Choco-1",599,300,"a34sd-5f678-9jhtftyd"),
(0002,"Amul","Ice Cream","Sub-Cream-2",299,460,"sdfgh-sdf-865hgf"),
(0003,"Dark Chocolate","Darkchoco","Sub-Dark-1",600,90,"rd-gfd-g78jg");

-- TASK6: UPDATE THE STOCK QUANTITY OF THE PRODUCT WHERE PRODUCTID MATCHES THE SPECIFIC ID
update amazon.products
set StockQuantity=550
where ProductID="0006853B-74cb-44a2-91ed-699aa31c5b5b";

-- Task7: DELETE SUPPLIERNAME FROM THE SUPPLIERS TABLE WHERE THIRE CITY MATCHES THE SPECIFIC VALUE 
 delete from amazon.suppliers
 where City="South Debra";
 
 
 -- SQL CONSTRAINTS AND OPERATORS
-- TASK8(1): ADD CHECK CONSTRAINT TO ENSURE THAT RATINGS IN THE REVIEWS TABLE ARE BETWEEN 1 AND 5
alter table amazon.reviews
add check (Rating between 1 and 5);
-- TASK8(2): ADD A DEFAULT CONSTRAINT FOR THE PRIME MEMBERS COLUMN IN THE CUSTOMERS TABLE(DEFAULT VALUE "NO")
alter table amazon.customers
modify PrimeMember VARCHAR(50) default "NO";

                                            --     CLAUSES AND AGGREGATIONS --
-- TASK9: WRITE QUERIES USING
-- WHERE CLAUSE TO FIND ORDERS PLACED AFTER 2024-01-01.alter
select*from amazon.orders
where OrderDate>("2024-01-01");

-- HAVING CLAUSE TO LIST PRODUCTS WITH AVERAGE RATINGS GREATER THAN 4
select ProductID, avg(rating) from amazon.reviews
group by ProductID
having avg(rating)>4;

select p.ProductName,AVG(r.Rating) as ratings_sale from amazon.reviews 
right join amazon.products as p
on p.ProductID=r.ProductID 
group by p.ProductName
having avg(r.Rating)>4;

-- GROUP BY and ORDER BY CLAUSES TO RANK PRODUCTS BY TOTAL SALES
select ProductName,sum(PricePerUnit),dense_rank() 
over(order by sum(PricePerUnit) desc) as ran from amazon.products
group by ProductName;

 
 -- TASK 10 : IDENTIFYING HIGH VALUE CUSTOMERS
 -- TASK10(1) CALCULATE EACH CUSTOMERS TOTAL SPENDING
 select CustomerID,SUM(OrderAmount) from amazon.orders
 group by CustomerID;
 
 -- Task 10(2) rank customers based on their spending
 select CustomerID,SUM(OrderAmount) as total_spending,DENSE_RANK() OVER(ORDER BY SUM(OrderAmount) desc) as spendrank
 from amazon.orders
 group by CustomerID;
 
 -- TASK 10(3) IDENTIFY CUSTOMERS WHO HAVE SPENT MORE THAN 5000
  
 select CustomerID,sum(OrderAmount) as total_spend from amazon.orders
 group by CustomerID
 having sum(OrderAmount)>5000;
 
 
                              -- COMPLEX AGGREGATIONS AND JOINS --
-- TASK11: USE SQL TO 
-- JOIN THE ORDERS AND ORDERDETAILS TABLES TO CALCULATE TOTAL REVANUE PER ORDER
select o.OrderID,d.ProductID,sum(d.Quantity*d.UnitPrice) 
over(partition by CustomerID order by OrderAmount) as total_rev
from amazon.order_details as d
right join amazon.orders as o
on d.OrderID=o.OrderID;

select*from amazon.order_details;
-- IDENTIFY THE CUSTOMERS WHO PLACED THE MOST ORDERS IN A SPECIFIC TIME PERIOD
select c.CustomerID,c.Name,count(o.OrderID) as total_ord
from amazon.customers as c
inner join amazon.orders as o
on c.CustomerID=o.CustomerID
where o.OrderDate>="2025-01-01" and o.OrderDate<"2025-02-01"
group by c.CustomerID,c.Name
order by total_ord desc
limit 1;

-- FIND THE SUPPLIER WITH THE MOST PRODUCTS IN STOCK
select s.SupplierName, s.SupplierID,sum(p.StockQuantity) as total_stock
from amazon.suppliers as s
right join amazon.products as p
on s.SupplierID=p.SupplierID
group by s.SupplierID order by total_stock desc
limit 1;

-- TASK 12
-- SEPARATE PRODUCT CATOGERYS AND SUBCATEGORIES INTO NEW TABLE
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE subcategories (
    subcategory_id INT PRIMARY KEY AUTO_INCREMENT,
    subcategory_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
);      

--                         SUBQUERIES AND NESTED QUERIES
-- TASK13(1) IDENTIFY THE TOP 3PRODUCTS BASED ON SALES REVENUE
SELECT ProductID,ProductName,SUM(StockQuantity * PricePerUnit) AS total_revenue
FROM amazon.products
GROUP BY ProductID
ORDER BY total_revenue DESC
LIMIT 3;
-- TASK 13(2) FIND CUSTOMERS WHO HAVENT PLACED ANY ORDER
SELECT c.CustomerID, c.Name
FROM customers as c
LEFT JOIN orders as o 
ON c.CustomerID = o.CustomerID
WHERE o.CustomerID IS NULL;

--                        REAL WORLD ANALYSIS
-- TASK 14(1)    WHICH CITIES HAVE THE HIGHEST CONCEBTRATION OF PRIME MEMBERS
SELECT City,COUNT(*) AS PrimeMember_Count
FROM amazon.customers
WHERE PrimeMember = 1
GROUP BY city
ORDER BY PrimeMember DESC;
--   TASK 14(2)  WT ARE THE TOP 3 MOST FREQUENTIY ORDER CATEGORIES
                              
 select p.Category,count(o.ProductID)
 from amazon.products as p
 right join amazon.order_details as o
 on o.ProductID=p.ProductID
 group by O.ProductID
 order by p.Category desc limit 3;
 
