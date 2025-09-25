#Declare the name of the database to be used.
USE restaurant_ratings;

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