use classicmodels;

-- Question number 1

-- Q1.A
select employeenumber, firstname, lastname
from employees
where jobtitle = "sales rep"
and reportsto = 1102;

-- Q1.B
select * from products;

select distinct productline
from products
where productline like "%cars";

-- Question number 2
select * from customers;

SELECT 
    customerNumber,
    customerName,
    CASE 
        WHEN country IN ('USA', 'Canada') THEN 'North America'
        WHEN country IN ('UK', 'France', 'Germany') THEN 'Europe'
        ELSE 'Other'
    END AS CustomerSegment
FROM Customers;

-- Question number 3

-- Q3.A
select * from orderdetails;

select productcode,
sum(quantityordered) as total_ordered
from orderdetails
group by productcode
order by total_ordered desc limit 10;

-- Q3.B
select * from payments;

select 
monthname(paymentdate) as payment_month,
count(*) as num_payments
from payments
group by monthname(paymentdate)
having count(*) > 20
order by num_payments desc;

-- Question number 4

create database customers_orders;
use customers_orders;

-- Q4.A
CREATE TABLE Customers 
(customer_id INT AUTO_INCREMENT PRIMARY KEY,
first_name VARCHAR(50) NOT NULL,
last_name VARCHAR(50) NOT NULL,
email VARCHAR(255) UNIQUE,
phone_number VARCHAR(20));

-- Q4.B
create table orders
(order_id int auto_increment primary key, 
customer_id int, 
order_date date, 
total_amount decimal(10,2),
constraint fk_customer foreign key (customer_id) references customers (customer_id),
constraint chk_total_amount check (total_amount >0));

select * from orders;

-- Question number 5

SELECT 
c.country,
COUNT(o.orderNumber) AS order_count
FROM Customers c
JOIN Orders o 
ON c.customerNumber = o.customerNumber
GROUP BY c.country
ORDER BY order_count DESC
LIMIT 5;

-- Question number 6

create table project 
(employeeid int auto_increment primary key, 
fullname varchar(50) not null, 
gender enum ("male","female"), 
managerid int);

INSERT INTO project (FullName, Gender, ManagerID) VALUES
('Pranaya', 'Male', 3),
('Priyanka', 'Female', 1),
('Preety', 'Female', NULL),
('Anurag', 'Male', 1),
('Sambit', 'Male', 1),
('Rajesh', 'Male', 3),
('Hina', 'Female', 3);

SELECT 
m.FullName AS ManagerName,
e.FullName AS EmpName
FROM project e
JOIN project m
ON e.ManagerID = m.EmployeeID;

-- Question number 7

CREATE TABLE facility 
(Facility_ID INT,
Name VARCHAR(100),
State VARCHAR(100),
Country VARCHAR(100));

-- alter table

ALTER TABLE facility
MODIFY Facility_ID INT AUTO_INCREMENT PRIMARY KEY;

ALTER TABLE facility
ADD City VARCHAR(100) NOT NULL AFTER Name;

-- Question number 8

CREATE VIEW product_category_sales AS
SELECT 
pl.productLine,SUM(od.quantityOrdered * od.priceEach) AS total_sales,
COUNT(DISTINCT o.orderNumber) AS number_of_orders
FROM ProductLines pl
JOIN Products p 
ON pl.productLine = p.productLine
JOIN OrderDetails od 
ON p.productCode = od.productCode
JOIN Orders o 
ON od.orderNumber = o.orderNumber
GROUP BY pl.productLine;

SELECT * FROM product_category_sales;

-- Question number 9
USE classicmodels;

DELIMITER //

CREATE PROCEDURE Get_country_payments(
    IN input_year INT,
    IN input_country VARCHAR(50))
BEGIN
    SELECT 
        input_year AS Year,
        input_country AS Country,
        CONCAT(ROUND(SUM(p.amount) / 1000), 'K') AS Total_Amount
    FROM Customers c
    JOIN Payments p 
        ON c.customerNumber = p.customerNumber
    WHERE YEAR(p.paymentDate) = input_year
      AND c.country = input_country;
END //

DELIMITER ;

CALL Get_country_payments(2003, 'France');

-- Question number 10

-- Q10.A
SELECT c.customerName,
COUNT(o.orderNumber) AS Order_count,  
DENSE_RANK() OVER (ORDER BY COUNT(o.orderNumber) DESC) AS order_frequency_rnk
FROM Customers c
JOIN Orders o 
ON c.customerNumber = o.customerNumber
GROUP BY c.customerName
ORDER BY Order_count DESC;

-- Q10.B
WITH monthly_orders AS (SELECT 
YEAR(orderDate) AS order_year,
MONTH(orderDate) AS order_month_num,
MIN(MONTHNAME(orderDate)) AS order_month,
COUNT(orderNumber) AS order_count
FROM Orders
GROUP BY YEAR(orderDate), MONTH(orderDate))
SELECT order_year,order_month,order_count,
CONCAT(ROUND((order_count - LAG(order_count) OVER (PARTITION BY order_month_num ORDER BY order_year)) 
/ LAG(order_count) OVER (PARTITION BY order_month_num ORDER BY order_year) * 100,0),'%') AS YoY_change
FROM monthly_orders
ORDER BY order_year, order_month_num;

SET GLOBAL sql_mode=(SELECT REPLACE(@@sql_mode,'ONLY_FULL_GROUP_BY',''));

-- Question number 11

SELECT 
productLine,
COUNT(*) AS Total
FROM Products
WHERE buyPrice > (SELECT AVG(buyPrice) FROM Products)
GROUP BY productLine;

-- Question number 12

CREATE TABLE Emp_EH (
    EmpID INT PRIMARY KEY,
    EmpName VARCHAR(100),
    EmailAddress VARCHAR(100));
    
    DELIMITER $$

CREATE PROCEDURE InsertEmpEH (
    IN p_EmpID INT,
    IN p_EmpName VARCHAR(100),
    IN p_EmailAddress VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error occurred' AS Message;
    END;

    INSERT INTO Emp_EH (EmpID, EmpName, EmailAddress)
    VALUES (p_EmpID, p_EmpName, p_EmailAddress);

    SELECT 'Insert successful' AS Message;
END $$

DELIMITER ;

-- Question number 13

CREATE TABLE Emp_BIT (
Name VARCHAR(100),
Occupation VARCHAR(100),
Working_date DATE,
Working_hours INT);

INSERT INTO Emp_BIT VALUES
('Robin', 'Scientist', '2020-10-04', 12),
('Warner', 'Engineer', '2020-10-04', 10),
('Peter', 'Actor', '2020-10-04', 13),
('Marco', 'Doctor', '2020-10-04', 14),
('Brayden', 'Teacher', '2020-10-04', 12),
('Antonio', 'Business', '2020-10-04', 11);

DELIMITER $$

CREATE TRIGGER trg_before_insert_EmpBIT
BEFORE INSERT ON Emp_BIT
FOR EACH ROW
BEGIN
    IF NEW.Working_hours < 0 THEN
        SET NEW.Working_hours = ABS(NEW.Working_hours);
    END IF;
END$$

DELIMITER ;

-- -----------------------------------------------------------------------------

INSERT INTO Emp_BIT VALUES ('TestUser', 'Tester', '2020-10-05', -8);












    
    


