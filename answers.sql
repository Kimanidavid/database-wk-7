# Question 1
USE salesDB;
DROP TABLE IF EXISTS ProductDetail_1NF;

USE salesDB;

WITH RECURSIVE SplitProducts AS (
  SELECT
    OrderID,
    CustomerName,
    TRIM(SUBSTRING_INDEX(Products, ',', 1)) AS Product,
    CASE 
      WHEN LOCATE(',', Products) > 0 THEN 
        TRIM(SUBSTRING(Products, LOCATE(',', Products) + 1))
      ELSE 
        ''
    END AS Remaining
  FROM ProductDetail

  UNION ALL

  SELECT
    OrderID,
    CustomerName,
    TRIM(SUBSTRING_INDEX(Remaining, ',', 1)) AS Product,
    CASE 
      WHEN LOCATE(',', Remaining) > 0 THEN 
        TRIM(SUBSTRING(Remaining, LOCATE(',', Remaining) + 1))
      ELSE 
        ''
    END AS Remaining
  FROM SplitProducts
  WHERE Remaining <> ''
)

SELECT
  OrderID,
  CustomerName,
  Product
FROM SplitProducts
ORDER BY OrderID;


# Question 2
-- TRANSFORMING TO 2NF
USE salesDB;
-- Drop tables if they exist
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS OrderDetails;

-- Create Orders table (order-level)
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerName VARCHAR(100)
);

-- Create OrderDetails table (product-level)
CREATE TABLE OrderDetails (
    OrderID INT,
    Product VARCHAR(100),
    Quantity INT,
    PRIMARY KEY (OrderID, Product),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

-- Insert distinct order-level data
INSERT INTO Orders (OrderID, CustomerName)
SELECT DISTINCT OrderID, CustomerName
FROM ProductDetail_1NF;

-- Insert product-level data
INSERT INTO OrderDetails (OrderID, Product, Quantity)
SELECT OrderID, Product, Quantity
FROM ProductDetail_1NF;


SELECT * FROM Orders;
SELECT * FROM OrderDetails;