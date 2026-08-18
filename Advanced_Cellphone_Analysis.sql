--SQL Advance Case Study


/* =========================================================
   Q1. List all states where customers purchased cellphones
       from 2005 onwards.
   ========================================================= */

WITH STATE 
AS(
     SELECT YEAR(Date) AS DATE, State, SUM(Quantity) AS COUNT  FROM DIM_LOCATION AS L
     INNER JOIN FACT_TRANSACTIONS AS T
     ON L.IDLocation=T.IDLocation
     WHERE YEAR(DATE) >= 2005
     GROUP BY State, YEAR(DATE)
)
SELECT DISTINCT State FROM STATE


/* =========================================================
   Q2. What state in the US is buying the most 'Samsung'
   cell phones?
   ========================================================= */


SELECT Country, State, Manufacturer_Name, COUNT(Quantity) AS COUNT
FROM DIM_LOCATION AS L
INNER JOIN FACT_TRANSACTIONS AS T
ON L.IDLocation=T.IDLocation
INNER JOIN DIM_MODEL AS M
ON T.IDModel=M.IDModel
INNER JOIN DIM_MANUFACTURER AS MF
ON M.IDManufacturer=MF.IDManufacturer
WHERE Country='US' AND Manufacturer_Name= 'SAMSUNG'
GROUP BY Country, State, Manufacturer_Name


/* =========================================================
   Q3. Show the number of transactions for each model per
   zip code per state.
   ========================================================= */


SELECT T.IDModel,ZipCode,State, count(ZipCode) AS MODEL_COUNT
FROM FACT_TRANSACTIONS AS T
INNER JOIN DIM_LOCATION AS L
ON T.IDLocation=L.IDLocation
INNER JOIN DIM_MODEL AS M
ON M.IDModel=T.IDModel
GROUP BY T.IDModel,State,ZipCode


/* =========================================================
   Q4. Show the cheapest cellphone (Output should contain
   the price also)
   ========================================================= */

SELECT TOP 1 Model_Name, Unit_price AS MIN_PRICE
FROM DIM_MODEL
ORDER BY MIN_PRICE

/* =========================================================
   Q5. Find out the average price for each model in the top5
   manufacturers in terms of sales quantity and order by
   average price.  
   ========================================================= */

SELECT T.IDMODEL,Manufacturer_Name,AVG(TotalPrice) AS AVG_PRICE, SUM(Quantity) AS TOTAL_SALES
FROM FACT_TRANSACTIONS AS T
INNER JOIN DIM_MODEL AS M
ON T.IDModel=M.IDModel
INNER JOIN DIM_MANUFACTURER AS MF
ON M.IDManufacturer=MF.IDManufacturer
GROUP BY T.IDMODEL,Manufacturer_NamE
ORDER BY AVG_PRICE DESC

/* =========================================================
   Q6. List the names of the customers and the average amount
   spent in 2009, where the average is higher than 500   
   ========================================================= */

SELECT Customer_Name, YEAR(DATE),AVG(TotalPrice) AS Avg_Price
FROM FACT_TRANSACTIONS AS T
INNER JOIN DIM_CUSTOMER AS C
ON T.IDCustomer=C.IDCustomer
WHERE YEAR(DATE)= 2009
GROUP BY Customer_Name, YEAR(Date)
HAVING AVG(TotalPrice) >500

/* =========================================================
   Q7. List if there is any model that was in the top 5 in
   terms of quantity, simultaneously in 2008, 2009 and 2010   
   ========================================================= */

SELECT * FROM
(
SELECT TOP 5 IDModel
FROM FACT_TRANSACTIONS --AS T
--INNER JOIN DIM_MODEL AS M
--ON T.IDModel=M.IDModel
WHERE YEAR(Date)= 2008
GROUP BY IDModel
ORDER BY SUM(QUANTITY) DESC) AS A
INTERSECT
SELECT * FROM (SELECT TOP 5 IDModel
FROM FACT_TRANSACTIONS --AS T
--INNER JOIN DIM_MODEL AS M
--ON T.IDModel=M.IDModel
WHERE YEAR(Date)= 2009
GROUP BY IDModel
ORDER BY SUM(QUANTITY) DESC) AS B
INTERSECT
SELECT * FROM (SELECT TOP 5 IDModel
FROM FACT_TRANSACTIONS --AS T
--INNER JOIN DIM_MODEL AS M
--ON T.IDModel=M.IDModel
WHERE YEAR(Date)= 2010
GROUP BY IDModel
ORDER BY SUM(QUANTITY) DESC) AS C

/* =========================================================
   Q8. Show the manufacturer with the 2nd top sales in the
   year of 2009 and the manufacturer with the 2nd top sales
   in the year of 2010.
   ========================================================= */

SELECT Manufacturer_Name,YEARS,TOTAL_SALES FROM(
            SELECT Manufacturer_Name,YEAR(date) AS YEARS,
            SUM(TotalPrice) AS TOTAL_SALES,
            DENSE_RANK() OVER (ORDER BY SUM(TOTALPRICE) DESC) AS RANKS
            FROM FACT_TRANSACTIONS AS T
            INNER JOIN DIM_MODEL AS M
            ON T.IDModel=M.IDModel
            INNER JOIN DIM_MANUFACTURER AS MF
            ON M.IDManufacturer=MF.IDManufacturer
            WHERE YEAR(DATE)= 2009
            GROUP BY MF.Manufacturer_Name,YEAR(date)
            ) AS X
WHERE RANKS=2
UNION 
SELECT Manufacturer_Name,YEARS,TOTAL_SALES
FROM(
            SELECT Manufacturer_Name,YEAR(date) AS YEARS,
            SUM(TotalPrice) AS TOTAL_SALES,
            DENSE_RANK() OVER (ORDER BY SUM(TOTALPRICE) DESC) AS RANKS
            FROM FACT_TRANSACTIONS AS T
            INNER JOIN DIM_MODEL AS M
            ON T.IDModel=M.IDModel
            INNER JOIN DIM_MANUFACTURER AS MF
            ON M.IDManufacturer=MF.IDManufacturer
            WHERE YEAR(DATE)= 2010
            GROUP BY MF.Manufacturer_Name,YEAR(date)
            ) AS X
WHERE RANKS=2


/* =========================================================
   Q9. Show the manufacturers that sold cellphones in 2010
   but did not in 2009.
   ========================================================= */

SELECT DISTINCT Manufacturer_Name--, YEAR(DATE), SUM(Quantity)
FROM FACT_TRANSACTIONS AS T
INNER JOIN DIM_MODEL AS  M
ON T.IDModel=M.IDModel
INNER JOIN DIM_MANUFACTURER AS MF
ON M.IDManufacturer=MF.IDManufacturer
WHERE YEAR(DATE)=2010
GROUP BY Manufacturer_Name--,YEAR(DATE)
EXCEPT
SELECT DISTINCT Manufacturer_Name--, YEAR(DATE), SUM(Quantity)
FROM FACT_TRANSACTIONS AS T
INNER JOIN DIM_MODEL AS  M
ON T.IDModel=M.IDModel
INNER JOIN DIM_MANUFACTURER AS MF
ON M.IDManufacturer=MF.IDManufacturer
WHERE YEAR(DATE)=2009
GROUP BY Manufacturer_Name--,YEAR(DATE)

/* =========================================================
   Q10. Find top 100 customers and their average spend,
   average quantity by each year. Also find the percentage
   of change in their spend.  
   ========================================================= */

SELECT *, ((avg_price - lag_price)/lag_price) AS PERCENTAGE_CHANGE FROM (
SELECT *, LAG(avg_price,1) OVER(PARTITION BY idcustomer ORDER BY YEAR) AS lag_price FROM (
SELECT Idcustomer, YEAR(DATE) AS YEAR, AVG(totalprice) AS avg_price , SUM(quantity) AS qty FROM FACT_TRANSACTIONS
WHERE IDCustomer in ( SELECT TOP 10 idcustomer FROM FACT_TRANSACTIONS
GROUP BY IDCustomer
ORDER BY SUM(totalprice) DESC)
GROUP BY IDCustomer,YEAR(DATE)
) AS A
) AS B

