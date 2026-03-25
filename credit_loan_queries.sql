use cleaned_credit_data;

SELECT 
    COUNT(*) AS Total_Loans,
    SUM(CASE WHEN Risk_Category = 'Low Risk' THEN 1 ELSE 0 END) AS Approved_Loans,
    SUM(CASE WHEN Risk_Category = 'High Risk' THEN 1 ELSE 0 END) AS Rejected_Loans,
    ROUND(
        SUM(CASE WHEN Risk_Category = 'Low Risk' THEN 1 ELSE 0 END) * 1.0 / COUNT(*), 2
    ) AS Approval_Rate
FROM cleaned_credit_data;

SELECT 
    CASE 
        WHEN Age < 30 THEN 'Below 30'
        WHEN Age BETWEEN 30 AND 50 THEN '30-50'
        WHEN Age BETWEEN 51 AND 70 THEN '50-70'
        ELSE '70+'
    END AS Age_Group,
    COUNT(*) AS Total_Customers
FROM cleaned_credit_data
GROUP BY Age_Group;

SELECT 
    Risk_Category,
    COUNT(*) AS Total_Customers
FROM cleaned_credit_data
GROUP BY Risk_Category;

SELECT 
    Location,
    COUNT(*) AS Total_Customers
FROM cleaned_credit_data
GROUP BY Location
ORDER BY Total_Customers DESC;

SELECT 
    Location,
    COUNT(*) AS Total_Loans,
    SUM(CASE WHEN Risk_Category = 'Low Risk' THEN 1 ELSE 0 END) AS Approved,
    SUM(CASE WHEN Risk_Category = 'High Risk' THEN 1 ELSE 0 END) AS Rejected,
    ROUND(
        SUM(CASE WHEN Risk_Category = 'Low Risk' THEN 1 ELSE 0 END) * 1.0 / COUNT(*) * 100, 2
    ) AS Approval_Rate_Percent
FROM cleaned_credit_data
GROUP BY Location
ORDER BY Approval_Rate_Percent DESC;

SELECT 
    Employment_Status,
    COUNT(*) AS Total_Customers,
    ROUND(AVG(Credit_Score), 2) AS Avg_Credit_Score,
    ROUND(AVG(Income), 2) AS Avg_Income,
    ROUND(AVG(Loan_Balance), 2) AS Avg_Loan_Balance
FROM cleaned_credit_data
GROUP BY Employment_Status
ORDER BY Avg_Credit_Score DESC;

SELECT 
    Credit_Card_Type,
    COUNT(*) AS Total_Customers,
    SUM(CASE WHEN Risk_Category = 'High Risk' THEN 1 ELSE 0 END) AS High_Risk_Customers,
    SUM(CASE WHEN Risk_Category = 'Low Risk' THEN 1 ELSE 0 END) AS Low_Risk_Customers,
    ROUND(
        SUM(CASE WHEN Risk_Category = 'High Risk' THEN 1 ELSE 0 END) * 1.0 / COUNT(*) * 100, 2
    ) AS High_Risk_Percent
FROM cleaned_credit_data
GROUP BY Credit_Card_Type
ORDER BY High_Risk_Percent DESC;

SELECT 
    Customer_ID,
    Age,
    Income,
    Credit_Score,
    Loan_Balance,
    Employment_Status,
    Risk_Category
FROM cleaned_credit_data
WHERE Risk_Category = 'High Risk'
ORDER BY Loan_Balance DESC
LIMIT 5;

CREATE TABLE city_info (
    Location VARCHAR(50),
    Region VARCHAR(50),
    City_Tier VARCHAR(20)
);

INSERT INTO city_info VALUES
('New York', 'East', 'Tier 1'),
('Chicago', 'Midwest', 'Tier 1'),
('Los Angeles', 'West', 'Tier 1'),
('Houston', 'South', 'Tier 2'),
('Phoenix', 'West', 'Tier 2');

SELECT * FROM city_info;

SELECT 
    c.Location,
    ci.Region,
    ci.City_Tier,
    COUNT(*) AS Total_Loans,
    SUM(CASE WHEN c.Risk_Category = 'Low Risk' THEN 1 ELSE 0 END) AS Approved,
    ROUND(
        SUM(CASE WHEN c.Risk_Category = 'Low Risk' THEN 1 ELSE 0 END) * 1.0 / COUNT(*) * 100, 2
    ) AS Approval_Rate_Percent
FROM cleaned_credit_data c
JOIN city_info ci 
    ON c.Location = ci.Location
GROUP BY c.Location, ci.Region, ci.City_Tier
ORDER BY Approval_Rate_Percent DESC;


SELECT 
    ci.Region,
    ci.City_Tier,
    COUNT(*) AS Total_Customers,
    ROUND(AVG(c.Credit_Score), 2) AS Avg_Credit_Score,
    ROUND(AVG(c.Income), 2) AS Avg_Income,
    ROUND(AVG(c.Loan_Balance), 2) AS Avg_Loan_Balance,
    SUM(CASE WHEN c.Risk_Category = 'High Risk' THEN 1 ELSE 0 END) AS High_Risk_Count
FROM cleaned_credit_data c
JOIN city_info ci 
    ON c.Location = ci.Location
GROUP BY ci.Region, ci.City_Tier
ORDER BY Avg_Credit_Score DESC;

SELECT 
    c.Customer_ID,
    c.Location,
    ci.Region,
    c.Credit_Score,
    c.Risk_Category,
    ROUND(avg_data.Avg_City_Credit_Score, 2) AS City_Avg_Credit_Score
FROM cleaned_credit_data c
JOIN city_info ci 
    ON c.Location = ci.Location
JOIN (
    SELECT 
        Location,
        AVG(Credit_Score) AS Avg_City_Credit_Score
    FROM cleaned_credit_data
    GROUP BY Location
) avg_data 
    ON c.Location = avg_data.Location
WHERE c.Credit_Score < avg_data.Avg_City_Credit_Score
ORDER BY c.Location, c.Credit_Score ASC;

SELECT 
    c.Customer_ID,
    c.Location,
    ci.Region,
    c.Loan_Balance,
    c.Risk_Category,
    c.Credit_Score,
    RANK() OVER (
        PARTITION BY c.Location 
        ORDER BY c.Loan_Balance DESC
    ) AS Rank_Within_City
FROM cleaned_credit_data c
JOIN city_info ci
    ON c.Location = ci.Location
ORDER BY c.Location, Rank_Within_City;

CREATE TABLE high_risk_log (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID VARCHAR(20),
    Credit_Score FLOAT,
    Loan_Balance FLOAT,
    Location VARCHAR(50),
    Logged_At DATETIME
);

DELIMITER $$

CREATE TRIGGER after_high_risk_insert
AFTER INSERT ON cleaned_credit_data
FOR EACH ROW
BEGIN
    IF NEW.Risk_Category = 'High Risk' THEN
        INSERT INTO high_risk_log (
            Customer_ID,
            Credit_Score,
            Loan_Balance,
            Location,
            Logged_At
        )
        VALUES (
            NEW.Customer_ID,
            NEW.Credit_Score,
            NEW.Loan_Balance,
            NEW.Location,
            NOW()
        );
    END IF;
END$$

DELIMITER ;

-- Insert a High Risk customer
INSERT INTO cleaned_credit_data
    (Customer_ID, Age, Income, Credit_Score, 
     Loan_Balance, Location, Risk_Category, 
     Employment_Status, Credit_Card_Type)
VALUES 
    ('CUST0501', 35, 45000, 320, 
     95000, 'Chicago', 'High Risk', 
     'Unemployed', 'Standard');
     
     SELECT * FROM high_risk_log;
     
     DELIMITER $$

CREATE PROCEDURE GetCustomersByRisk(IN risk_type VARCHAR(20))
BEGIN
    SELECT 
        Customer_ID,
        Age,
        Income,
        Credit_Score,
        Loan_Balance,
        Location,
        Employment_Status,
        Risk_Category
    FROM cleaned_credit_data
    WHERE Risk_Category = risk_type
    ORDER BY Credit_Score DESC;
END$$

DELIMITER ;

-- Get all High Risk customers
CALL GetCustomersByRisk('High Risk');