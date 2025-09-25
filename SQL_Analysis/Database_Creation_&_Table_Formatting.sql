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













