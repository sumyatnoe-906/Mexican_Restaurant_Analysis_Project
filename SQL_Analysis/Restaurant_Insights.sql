#Declare the name of the database to be used.
USE restaurant_ratings;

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