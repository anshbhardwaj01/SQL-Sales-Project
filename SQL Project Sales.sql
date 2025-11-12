create database sqlproject
use sqlproject

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY,
    FullName NVARCHAR(100),
    Email NVARCHAR(100),
    Region NVARCHAR(50)
);

INSERT INTO Customers (FullName, Email, Region)
VALUES ('Ankit', 'Ankit@example.com', 'North'),
       ('Ansh', 'Ansh@example.com', 'North'),('Madhav', 'Madhav@example.com', 'North'),('Gaurav', 'Gaurav@example.com', 'South'),
	   ('Harsh', 'Harsh@example.com', 'South'),('Himanshu', 'Himanshu@example.com', 'East'),('Mohit', 'Mohit@example.com', 'West')

 select * from Customers


 CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY,
    ProductName NVARCHAR(100),
    Category NVARCHAR(50),
    Price DECIMAL(10,2)
	)

INSERT INTO Products (ProductName, Category, Price)
VALUES ('Laptop', 'Electronics', 800),
       ('Desk Chair', 'Furniture', 120),('Keyboard', 'Electronics', 150),('Table', 'Furniture', 200),
       ('Mouse', 'Electronics', 60),('Printer', 'Electronics', 250),('Headphones', 'Electronics', 100)

select * from products


CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY,
    CustomerID INT FOREIGN KEY REFERENCES Customers(CustomerID),
    OrderDate DATE
);

INSERT INTO Orders (CustomerID, OrderDate)
VALUES (1, '2023-10-01'),
       (2, '2023-10-02'),(3, '2023-11-01'),(4, '2023-12-31'),(5, '2024-07-02'),(6, '2025-08-10'),(6, '2025-08-16'),
	   (1, '2025-09-09'),(2, '2025-01-01'),(3, '2025-11-10')


select * from Orders


CREATE TABLE OrderItems (
    OrderItemID INT PRIMARY KEY IDENTITY,
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT
);


INSERT INTO OrderItems (OrderID, ProductID, Quantity)
VALUES(1,2,1),(2,6,1),(3,4,1),
	 (2,5,2),(9,7,5),(4,2,1),(10,1,2),
	 (6,6,1),(8,3,1),(5,7,2),(7,2,1)
select * from OrderItems

select * from Customers
select * from Products
select * from Orders
select * from OrderItems

--------Total Revenue by Region----------

select c.Region,sum(p.Price * oi.Quantity) as TotalRevenue 
from Customers as c
join Orders as o on c.CustomerID = o.CustomerID
join OrderItems as oi on o.OrderID = oi.OrderID
join Products as p on oi.ProductID = p.ProductID
group by c.Region
order by TotalRevenue desc


-------Top 5 Customers by Revenue-----------

select top 5 c.fullname as CustomerName,
sum(p.Price * oi.Quantity) as TotalSpent
from Customers as c
join orders as o on c.CustomerID = o.CustomerID
join OrderItems as oi on o.OrderID = oi.OrderID
join Products as p on oi.ProductID = p.ProductID
group by c.FullName
order by TotalSpent desc


-------Customer Order Summary------------

create procedure customerordersummary
@customerID int

as
begin
   
     select c.fullname, count(o.OrderID) as TotalOrders,
	 sum(oi.Quantity) as TotalItems,
     sum(p.Price * oi.Quantity) as TotalSpent

	 from Customers as c

join Orders as o on c.CustomerID = o.CustomerID
join OrderItems as oi on o.OrderID = oi.OrderID
join Products as p on oi.ProductID = p.ProductID
where c.CustomerID = @customerID
Group by c.fullname;

End;

exec customerordersummary @customerID = 2;




------Best-Selling Products----------

select p.ProductName, p.Category,
sum(oi.Quantity) as TotalQuantitySold,
sum(p.price * oi.Quantity) as TotalRevenue
from OrderItems as oi
join Products as p on oi.ProductID = p.ProductID
group by p.ProductName, p.Category
order by TotalRevenue Desc


-------Monthly Sales Trend---------

select format(o.OrderDate, 'yyyy-MM') as month,
sum(p.Price * oi. Quantity) as TotalRevenue
from Orders as o
join OrderItems as oi on o.OrderID = oi.OrderID
join Products as p on oi.ProductID = p.ProductID
group by format(o.OrderDate, 'yyyy-MM')
order by MONTH


------Log Order Creation--------

create table OrderLog(
LogID int identity primary key,
OrderID int,
LogDate DateTime,
Messagees varchar(200)
)

create trigger trg_LogNewOrder

on Orders
After insert as
begin

       insert into OrderLog(OrderID, LogDate, Messagees)

	   select
	        i.OrderID,
			GETDATE(),
			CONCAT('New order created for CustomerID', i.CustomerID)
			from inserted i;

	end;

select * from OrderLog

INSERT INTO Orders (CustomerID, OrderDate)
VALUES (1, GETDATE());

select * from OrderLog
	  

------View for Reporting-------
create view SalesDetails as 
select
      o.OrderID,
	  c.fullname as CustomerName,
	  c.Region,
	  p.ProductName,
	  p.Category,
	  oi.Quantity,
	  (p.Price * oi.Quantity) as LineTotal,
	  o.OrderDate

from Orders as o

join Customers as c on o.CustomerID = c.CustomerID
join OrderItems as oi on o.OrderID = oi.OrderID
join Products as p on oi.ProductID = p.ProductID

select * from SalesDetails


