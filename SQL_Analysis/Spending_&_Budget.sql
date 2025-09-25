#Declare the name of the database to be used.
USE restaurant_ratings;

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