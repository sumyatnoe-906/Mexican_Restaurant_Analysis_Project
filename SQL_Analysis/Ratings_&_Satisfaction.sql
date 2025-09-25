#Declare the name of the database to be used.
USE restaurant_ratings;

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