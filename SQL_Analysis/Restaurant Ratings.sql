#Create a Database for restaurant ratings.
CREATE DATABASE IF NOT EXISTS restaurant_ratings;

#Declare the name of the database to be used.
USE restaurant_ratings;

#Retrieve each table to check if it contains valid data.
-- restaurant_table
SELECT *
FROM restaurants;

-- consumer table
SELECT *
FROM consumers;

-- rating table
SELECT *
FROM ratings;

-- consumer preferences
SELECT *
FROM consumer_preferences;

-- restaurant cuisines
SELECT *
FROM restaurant_cuisines;

#Change the column names from 'ï»¿Consumer_ID' to 'Consumer_ID' in each table.
ALTER TABLE consumers
CHANGE COLUMN ï»¿Consumer_ID Consumer_ID text;
ALTER TABLE consumer_preferences
CHANGE COLUMN ï»¿Consumer_ID Consumer_ID text;
ALTER TABLE ratings
CHANGE COLUMN ï»¿Consumer_ID Consumer_ID text;

#Change the column names from 'ï»¿Restaurant_ID' to 'Restaurant_ID' in each table.
ALTER TABLE restaurant_cuisines
CHANGE COLUMN ï»¿Restaurant_ID Restaurant_ID int;
ALTER TABLE restaurants
CHANGE COLUMN ï»¿Restaurant_ID Restaurant_ID int;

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

#Restaurant_Insights
-- Which city has the highest number of restaurants?
SELECT City, COUNT(Restaurant_ID) AS no_of_restaurants
FROM restaurants
GROUP BY City
ORDER BY no_of_restaurants DESC
LIMIT 1;

-- What percentage of restaurants are franchises vs. independent?
SELECT 
    CASE 
        WHEN Franchise = 'Yes' THEN 'Franchise'
        WHEN Franchise = 'No' THEN 'Independent'
        ELSE 'Unknown'
    END AS Restaurant_Type,
    COUNT(Restaurant_ID) AS no_of_restaurants,
    ROUND(
        (COUNT(Restaurant_ID) * 100.0 / SUM(COUNT(Restaurant_ID)) OVER()), 2
    ) AS percentage_of_restaurants
FROM Restaurants
GROUP BY Restaurant_Type
ORDER BY no_of_restaurants DESC;

-- Which cuisines are most common across restaurants in Mexico?
SELECT 
    rc.Cuisine, 
    COUNT(*) AS common_restaurant
FROM restaurants r
INNER JOIN restaurant_cuisines rc
    ON r.Restaurant_ID = rc.Restaurant_ID
WHERE r.Country = 'Mexico'
GROUP BY rc.Cuisine
ORDER BY common_restaurant DESC;

-- Do restaurants with parking attract higher ratings compared to those without?
SELECT  
	CASE
    WHEN Parking = 'Yes' THEN 'Parking'
    WHEN Parking = 'None' THEN 'None_Parking'
    WHEN Parking = 'Public' THEN 'Public'
    ELSE 'UNKNOWN'
    END AS Parking_Status,
    COUNT(*) AS num_parking,
    ROUND(AVG(Overall_Rating), 2) AS overall_rating_Status,
	ROUND(AVG(Food_Rating), 2) AS food_rating_Status,
    ROUND(AVG(Service_Rating),2) AS Service_rating_Status
FROM restaurants r
INNER JOIN ratings rt
	ON r.Restaurant_ID = rt.Restaurant_ID
GROUP BY Parking_Status;

-- Does alcohol service (None, Wine & Beer, Full Bar) influence average ratings?
SELECT 
	Alcohol_Service,
	ROUND(AVG(Overall_Rating), 2) AS overall_rating_Status,
	ROUND(AVG(Food_Rating), 2) AS food_rating_Status,
    ROUND(AVG(Service_Rating),2) AS Service_rating_Status
FROM restaurants r
INNER JOIN ratings rt
	ON r.Restaurant_ID = rt.Restaurant_ID
GROUP BY Alcohol_Service;


#Ratings & Satisfaction

-- Which restaurants have the highest overall ratings?
SELECT 
    r.Restaurant_ID, 
    r.Name, 
    r.City, 
    r.State, 
    r.Country,  
    ROUND(AVG(rt.Overall_Rating), 2) AS avg_overall_rating,
    COUNT(rt.Consumer_ID) AS num_reviews
FROM restaurants r
INNER JOIN ratings rt
    ON r.Restaurant_ID = rt.Restaurant_ID
GROUP BY r.Restaurant_ID, r.Name, r.City, r.State, r.Country
ORDER BY avg_overall_rating DESC, num_reviews DESC
LIMIT 10;

-- What is the average food vs. service rating across all restaurants?
USE restaurant_ratings;
SELECT 
    AVG(Food_Rating) AS average_food, 
    AVG(Service_Rating) AS average_service
FROM ratings;

-- Are certain cuisines rated higher on average than others?
SELECT rc.Cuisine, 
	ROUND(AVG(r.Food_Rating),2) AS average_food,
    ROUND(AVG(r.Service_Rating),2) AS average_service
FROM ratings r
INNER JOIN restaurant_cuisines rc
	ON r.Restaurant_ID = rc.Restaurant_ID
GROUP BY rc.Cuisine
ORDER BY average_food DESC,average_service DESC;

-- Which consumer demographics (e.g., age group, marital status, budget) give higher ratings?
SELECT 
    CASE 
        WHEN c.Age BETWEEN 18 AND 25 THEN '18-25'
        WHEN c.Age BETWEEN 26 AND 35 THEN '26-35'
        WHEN c.Age BETWEEN 36 AND 50 THEN '36-50'
        WHEN c.Age > 50 THEN '51+'
    END AS age_group,
    c.Marital_Status,
    c.Budget,
    AVG(r.Service_Rating) AS avg_service_rating,
    AVG(r.Food_Rating)    AS avg_food_rating
FROM consumers c
INNER JOIN ratings r
    ON c.Consumer_ID = r.Consumer_ID
GROUP BY age_group, c.Marital_Status, c.Budget
ORDER BY avg_service_rating DESC, avg_food_rating DESC;

-- Is there a difference in ratings given by consumers with children vs. without children?
SELECT 
	CASE
    WHEN c.Children IN ('Independent','Dependent','Kids') THEN 'Having_Children'
    ELSE 'Without_Children'
    END AS status_of_children,
    ROUND(AVG(r.Food_Rating),2) AS average_food_rating,
    ROUND(AVG(r.Service_Rating),2) AS average_service_rating
FROM ratings r
INNER JOIN consumers c
	ON r.Consumer_ID = c.Consumer_ID
GROUP BY status_of_children;

#Geographic Analysis

-- Which city or state has the best-rated restaurants overall?
SELECT rt.City, rt.State, ROUND(AVG(Overall_Rating),2) AS average_rate
FROM ratings r
INNER JOIN restaurants rt
	ON r.Restaurant_ID = rt.Restaurant_ID
GROUP BY rt.City, rt.State
ORDER BY average_rate DESC;


-- Do urban vs. non-urban areas (Area field) show different rating trends?
SELECT 
    CASE 
        WHEN rt.City IN ('San Luis Potosi', 'Cuernavaca') THEN 'Urban'
        ELSE 'Non-Urban'
    END AS Area_Type,
    ROUND(AVG(r.Overall_Rating), 2) AS avg_overall_rating,
    ROUND(AVG(r.Food_Rating), 2) AS avg_food_rating,
    ROUND(AVG(r.Service_Rating), 2) AS avg_service_rating,
    COUNT(*) AS num_reviews
FROM ratings r
INNER JOIN restaurants rt 
    ON r.Restaurant_ID = rt.Restaurant_ID
INNER JOIN consumers c 
    ON r.Consumer_ID = c.Consumer_ID
WHERE rt.Country = 'Mexico'
GROUP BY Area_Type
ORDER BY avg_overall_rating DESC;

-- Are certain cuisines more popular in specific regions/states of Mexico?
SELECT 
    r.State, 
    rc.Cuisine,
    COUNT(*) AS num_restaurants
FROM restaurants r
INNER JOIN restaurant_cuisines rc
    ON r.Restaurant_ID = rc.Restaurant_ID
WHERE r.Country = 'Mexico'
GROUP BY r.State, rc.Cuisine
ORDER BY r.State, num_restaurants DESC;

#Spending & Budget
USE restaurant_ratings;
-- What is the relationship between consumer budget and restaurant price levels?
SELECT 
    budget_level,
    Price,
    num_visits,
    ROUND(
        num_visits * 100.0 / SUM(num_visits) OVER(PARTITION BY budget_level), 2
    ) AS percentage_within_budget
FROM (
    SELECT 
        CASE 
            WHEN c.Budget = 'High' THEN 'High budget'
            WHEN c.Budget = 'Low' THEN 'Low budget'
            ELSE 'Unknown'
        END AS budget_level,
        rt.Price,
        COUNT(*) AS num_visits
    FROM ratings r
    INNER JOIN consumers c 
        ON r.Consumer_ID = c.Consumer_ID
    INNER JOIN restaurants rt 
        ON r.Restaurant_ID = rt.Restaurant_ID
    GROUP BY budget_level, rt.Price
) t
ORDER BY budget_level, percentage_within_budget DESC;

-- Do consumers with a higher budget rate restaurants differently than low-budget consumers?
SELECT
	CASE
    WHEN c.Budget = 'High' THEN 'High budget'
	WHEN c.Budget = 'Low' THEN 'Low budget'
	ELSE 'Unknown'
	END AS budget_level,
    rt.Price, COUNT(*) AS num_ratings, ROUND(AVG(Overall_Rating),2) AS avg_rating
FROM ratings r
INNER JOIN restaurants rt
	ON r.Restaurant_ID = rt.Restaurant_ID
INNER JOIN consumers c
	ON r.Consumer_ID = c.Consumer_ID
GROUP BY budget_level, rt.Price
ORDER BY avg_rating DESC;

-- Is there a correlation between restaurant price and overall ratings?
SELECT 
    rt.Price,
    ROUND(AVG(r.Overall_Rating), 2) AS avg_rating,
    COUNT(*) AS num_ratings
FROM ratings r
INNER JOIN restaurants rt 
    ON r.Restaurant_ID = rt.Restaurant_ID
GROUP BY rt.Price
ORDER BY rt.Price;

#Advanced / Interesting Queries

-- Who are the top 10 most active consumers (based on number of ratings submitted)?
SELECT r.Consumer_ID, 
	c.Budget,
	COUNT(*) AS num_submitted_rating
FROM consumers c
INNER JOIN ratings r
	ON c.Consumer_ID = r.Consumer_ID
GROUP BY r.Consumer_ID, c.Budget
ORDER BY num_submitted_rating DESC
LIMIT 10;

-- Which restaurants serve the widest variety of cuisines?
SELECT 
    r.Restaurant_ID, r.Name, COUNT(DISTINCT rc.Cuisine) AS num_cuisines
FROM restaurants r
INNER JOIN restaurant_cuisines rc 
    ON r.Restaurant_ID = rc.Restaurant_ID
GROUP BY r.Restaurant_ID, r.Name
ORDER BY num_cuisines DESC;

-- Is there a correlation between service rating and overall rating?
SELECT 
    (AVG(r.Service_Rating * r.Overall_Rating) - AVG(r.Service_Rating) * AVG(r.Overall_Rating)) /
    (STDDEV(r.Service_Rating) * STDDEV(r.Overall_Rating)) AS correlation
FROM ratings r;

-- Which cuisines have the biggest gap between food rating and service rating?
SELECT 
    rc.Cuisine, ROUND(AVG(r.Food_Rating), 2) AS avg_food_rating,
    ROUND(AVG(r.Service_Rating), 2) AS avg_service_rating,
    ROUND(AVG(r.Food_Rating) - AVG(r.Service_Rating), 2) AS rating_gap
FROM ratings r INNER JOIN restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
GROUP BY rc.Cuisine
ORDER BY ABS(rating_gap) DESC;








