#Declare the name of the database to be used.
USE restaurant_ratings;

#Interesting Queries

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
