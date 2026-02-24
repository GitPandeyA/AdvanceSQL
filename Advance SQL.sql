## Q1. What is a Common Table Expression (CTE), and how does it improve SQL query readability?
-- Answer : A Common Table Expression (CTE) in MySQL is a temporary result set that is defined using the WITH clause and can be referenced within a SELECT, INSERT, UPDATE, or DELETE statement. CTEs were introduced in MySQL 8.0.

-- The CTE exists only for the duration of the query execution and works like a temporary table.
--     WITH cte_name AS (
    SELECT column1, column2
    FROM table_name
   WHERE condition )
       SELECT *
      FROM cte_name;
-- How CTE Improves Readability:
-- Makes Complex Queries Simple
			-- It breaks large queries into smaller logical parts, making them easier to understand.
-- Reduces Nested Subqueries
           -- Instead of writing deeply nested queries, CTEs provide a cleaner structure.
-- Improves Query Organization
           -- Multiple CTEs can be defined in one query, making the logic clear and well-structured.
-- Supports Recursive Queries
      -- MySQL supports WITH RECURSIVE for hierarchical data such as employee-manager relationships.

## Example:
          WITH high_salary AS (
           SELECT emp_id, salary
           FROM employees
           WHERE salary > 50000
          )
		   SELECT *
     FROM high_salary;
     
## Q2. Why are some views updatable while others are read-only? Explain with an example.
-- Answer : A view in MySQL is a virtual table created using a SELECT statement. A view can be updatable or read-only depending on how it is defined.

## Updatable View
-- A view is updatable when each row in the view corresponds to exactly one row in the base table.
-- Conditions:
#Based on a single table
#No JOIN
#No GROUP BY, DISTINCT, or aggregate functions (SUM, COUNT, etc.)
#No UNION

-- Example (Updatable View):

CREATE VIEW emp_view AS
SELECT emp_id, name, salary
FROM employees;

-- We can update it:
UPDATE emp_view
SET salary = 50000
WHERE emp_id = 101;
-- This works because the view directly represents rows from one table.

## Read-Only View
-- A view becomes read-only when it contains:

#JOIN
#GROUP BY
#Aggregate functions
#DISTINCT
#UNION

-- Example (Read-Only View):

CREATE VIEW dept_total AS
SELECT dept_id, SUM(salary) AS total_salary
FROM employees
GROUP BY dept_id;

-- This view cannot be updated because SUM() combines multiple rows, so MySQL cannot identify which row to modify.

## Q3. What advantages do stored procedures offer compared to writing raw SQL queries repeatedly?
-- Answer: A stored procedure in MySQL is a precompiled set of SQL statements stored in the database that can be executed whenever needed. It helps avoid writing the same SQL queries repeatedly.

Advantages of Stored Procedures:

#Code Reusability
   The procedure can be called multiple times without rewriting the same SQL code.
#Improved Performance
   Stored procedures are precompiled and stored in the database, which reduces query parsing and execution time.
#Better Security
   Users can be given permission to execute the procedure without direct access to the underlying tables.
#Reduced Network Traffic
   Instead of sending multiple SQL statements from the application, a single procedure call is sent to the server.
#Easy Maintenance
   Changes can be made in one place (inside the procedure) without modifying application code.
#Supports Programming Logic
  Stored procedures allow the use of variables, loops, conditions (IF, CASE), and error handling.

Example:
DELIMITER //
CREATE PROCEDURE GetEmployee(IN empId INT)
BEGIN
    SELECT * FROM employees WHERE emp_id = empId;
END //
DELIMITER ;

-- Call the procedure
CALL GetEmployee(101);


## Q4. What is the purpose of triggers in a database? Mention one use case where a trigger is essential.
-- Answer: A trigger in MySQL is a special type of stored program that automatically executes (fires) in response to certain events on a table, such as INSERT, UPDATE, or DELETE. Triggers are used to enforce rules, maintain data integrity, and automate actions in the database.

-- Purpose of Triggers:
# Maintain Data Integrity
    -- Automatically checks or modifies data before or after changes.
#Automatic Actions
     -- Performs actions without manual intervention when specific events occur.
#Audit and Logging
     -- Keeps track of changes made to important tables.
#Enforce Business Rules
     -- Ensures certain conditions are met before allowing data modification.

-- Example Use Case (Essential)

#Audit Log for Deleted Records
#Suppose we want to keep a record of deleted employees.

CREATE TRIGGER before_employee_delete
BEFORE DELETE ON employees
FOR EACH ROW
INSERT INTO employee_backup(emp_id, name, salary)
VALUES (OLD.emp_id, OLD.name, OLD.salary);

-- Now, whenever a record is deleted from the employees table, its details are automatically stored in the employee_backup table.
-- This is essential for maintaining history and preventing permanent data loss.

## Q5. Explain the need for data modelling and normalization when designing a database.
-- Answer: When designing a database, data modelling and normalization are important to ensure that data is organized, accurate, and efficient.

#1. Need for Data Modelling
-- Data modelling is the process of designing the structure of a database. It defines tables, attributes (columns), relationships, and constraints before creating the actual database.

#Importance of Data Modelling:

-- Clear Structure – Helps in organizing data logically.
-- Defines Relationships – Shows how tables are connected (e.g., primary key and foreign key).
-- Reduces Errors – Identifies problems before implementation.
-- Improves Communication – Helps developers and users understand the database design.
-- Efficient Database Design – Ensures proper planning before implementation.

#Without data modelling, the database may become confusing and inefficient.

#2. Need for Normalization
-- Normalization is the process of organizing data in a database to reduce redundancy and avoid anomalies. It divides large tables into smaller related tables and follows normal forms (1NF, 2NF, 3NF).

#Importance of Normalization:

-- Reduces Data Redundancy – Avoids duplicate data.
-- Prevents Update Anomalies – Ensures consistent data during insert, update, and delete operations.
-- Improves Data Integrity – Maintains accuracy and consistency.
-- Efficient Storage – Saves storage space.
-- Easy Maintenance – Makes the database easier to manage.

-- -- --- ---- ------
 
 CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

INSERT INTO Products VALUES
(1, 'Keyboard', 'Electronics', 1200),
(2, 'Mouse', 'Electronics', 800),
(3, 'Chair', 'Furniture', 2500),
(4, 'Desk', 'Furniture', 5500);

CREATE TABLE Sale (
    SaleID INT PRIMARY KEY,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
INSERT INTO Sale VALUES
(1, 1, 4, '2024-01-05'),
(2, 2, 10, '2024-01-06'),
(3, 3, 2, '2024-01-10'),
(4, 4, 1, '2024-01-11');


## Q6. Write a CTE to calculate the total revenue for each product
 -- (Revenues = Price × Quantity), and return only products where  revenue > 3000.
 -- Answer:  
            WITH RevenueCTE AS (
    SELECT 
        p.ProductID,
        p.ProductName,
        p.Price,
        SUM(s.Quantity) AS TotalQuantity,
        (p.Price * SUM(s.Quantity)) AS TotalRevenue
    FROM Products p
    JOIN Sale s ON p.ProductID = s.ProductID
    GROUP BY p.ProductID, p.ProductName, p.Price
)
SELECT ProductID, ProductName, TotalRevenue
FROM RevenueCTE
WHERE TotalRevenue > 3000;


## Q7. Create a view named vw_CategorySummary that shows:
 -- Category, TotalProducts, AveragePrice.
 -- Answer: 
           CREATE VIEW vw_CategorySummary AS
SELECT
    Category,
    COUNT(*) AS TotalProducts,
    AVG(Price) AS AveragePrice
FROM Products
GROUP BY Category;

Select * from vw_CategorySummary;

##  Q8. Create an updatable view containing ProductID, ProductName, and Price.
 -- Then update the price of ProductID = 1 using the view.
 -- Answer : 
              CREATE VIEW vw_ProductInfo AS
SELECT ProductID, ProductName, Price
FROM Products;

UPDATE vw_ProductInfo
SET Price = 1300
WHERE ProductID = 1;


## Q9. Create a stored procedure that accepts a category name and returns all products belonging to that category.
-- answer: 
           DELIMITER //

CREATE PROCEDURE GetProductsByCategory(IN cat_name VARCHAR(50))
BEGIN
    SELECT ProductID, ProductName, Category, Price
    FROM Products
    WHERE Category = cat_name;
END //

DELIMITER ;

CALL GetProductsByCategory('Electronics');

## Q10. Create an AFTER DELETE trigger on the Products table that archives deleted product rows into a new table ProductArchive. 
 -- The archive should store ProductID, ProductName, Category, Price, and DeletedAt timestamp.
 -- answer :
 #Step 1: Create the ProductArchive table
    CREATE TABLE ProductArchive (
    ProductID INT,
    ProductName VARCHAR(255),
    Category VARCHAR(100),
    Price DECIMAL(10,2),
    DeletedAt DATETIME
    );
    
#Step 2: Create the AFTER DELETE trigger
       
DELIMITER $$

CREATE TRIGGER trg_after_delete_products
AFTER DELETE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO ProductArchive (ProductID, ProductName, Category, Price, DeletedAt)
    VALUES (OLD.ProductID, OLD.ProductName, OLD.Category, OLD.Price, NOW());
END$$

DELIMITER ;

## Explanation:
-- AFTER DELETE ensures the trigger fires after a row is deleted from Products.
-- OLD.column_name refers to the values of the deleted row.
-- NOW() records the current timestamp as DeletedAt.
-- The trigger inserts the deleted row into the ProductArchive table automatically.