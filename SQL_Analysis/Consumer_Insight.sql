#Declare the name of the database to be used.
USE restaurant_ratings;

#Consumer Insights
-- What is the age distribution of customers?
SELECT
	CASE
		WHEN Age BETWEEN 18 AND 25 THEN '18-25'
		WHEN Age BETWEEN 26 AND 35 THEN '26-35'
		WHEN Age BETWEEN 36 AND 45 THEN '36-45'
		WHEN Age BETWEEN 46 AND 60 THEN '46-60'
		WHEN Age > 60 THEN '60+'
		ELSE 'Unknown' 
	END AS Age_Group,
    COUNT(*) AS Num_Of_Consumers
FROM consumers
GROUP BY Age_Group
ORDER BY Age_Group;

-- Which transportation method is most commonly used by consumers?
SELECT Transportation_Method, COUNT(Transportation_Method) As Num_Transport_Method
FROM consumers
GROUP BY Transportation_Method
ORDER BY Num_Transport_Method DESC
LIMIT 1;

-- Do smokers and non-smokers differ in their average restaurant ratings?
SELECT 
    CASE
		WHEN c.Smoker = 'Yes' THEN 'Smoker'
        WHEN c.Smoker = 'No' THEN 'None Smoker'
        ELSE 'UNKNOWN'
	END AS Status_of_smoking,
	AVG(r.Overall_Rating) AS Overall_Rating_AVG,
    AVG(r.Food_Rating) AS Food_Rating_AVG,
    AVG(r.Service_Rating) AS Service_Rating_AVG
FROM consumers c
INNER JOIN ratings r
	ON c.Consumer_ID = r.Consumer_ID
GROUP BY Status_of_smoking;

-- Which cuisines are most preferred by consumers?
SELECT rc.Cuisine, SUM(r.Overall_Rating) AS consumer_preference
FROM ratings r
INNER JOIN restaurant_cuisines rc
	ON r.Restaurant_ID = rc.Restaurant_ID
GROUP BY Cuisine
ORDER BY consumer_preference DESC;