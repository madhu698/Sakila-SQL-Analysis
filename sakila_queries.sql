/* Sakila Database Analysis
   Author: Madhu B K
   Purpose: Practice and Portfolio 
*/

-- 1. Films with PG-13 rating and rental rate of 2.99 or lower
SELECT * FROM film 
WHERE rental_rate <= 2.99 
  AND rating = 'PG-13';

-- 2. Films with 'Deleted Scenes' in special features (starting with M, released in 2006)
-- Note: special_features is a SET type in Sakila
SELECT title, special_features, release_year
FROM film
WHERE special_features LIKE '%Deleted Scenes%'
  AND title LIKE 'm%'
  AND release_year = 2006;

-- 3. Filtering active customers by specific naming patterns
SELECT * FROM customer
WHERE first_name LIKE 'm%'
  AND last_name LIKE '%R';

-- 4. Joining Rental and Customer tables to find rentals on a specific date
SELECT 
    r.rental_id,
    r.rental_date,
    r.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
WHERE DATE(r.rental_date) = '2005-07-26';

-- 5. Using DISTINCT to remove duplicate customer names from a single day's rentals
SELECT DISTINCT 
    r.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
WHERE DATE(r.rental_date) = '2005-07-26';

-- 6. Aggregating rental counts by date to track daily volume
SELECT 
    DATE(rental_date) AS rental_day, 
    COUNT(*) AS daily_rental_count
FROM rental
GROUP BY rental_day;

-- 7. Multi-table JOIN to find all films in the 'Sci-Fi' category
SELECT 
    f.title, 
    f.release_year, 
    c.name AS category_name
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
WHERE c.name = 'Sci-Fi';

-- 8. Customer-wise rental count report (Useful for loyalty programs)
SELECT 
    r.customer_id, 
    c.first_name, 
    c.email, 
    COUNT(*) AS total_rentals
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
GROUP BY r.customer_id, c.first_name, c.email
ORDER BY total_rentals DESC;

-- 9. Using a CTE to identify inventory items with low performance (1 or fewer rentals)
with low_rentals AS (
    SELECT inventory_id, COUNT(*) AS rental_count
    FROM rental
    GROUP BY inventory_id
    HAVING COUNT(*) <= 1
)
SELECT 
    lr.inventory_id, 
    i.film_id, 
    f.title
FROM low_rentals lr
JOIN inventory i ON i.inventory_id = lr.inventory_id
JOIN film f ON f.film_id = i.film_id;

-- 10. Tracking outstanding rentals (films not yet returned)
SELECT 
    r.rental_date, 
    r.customer_id, 
    i.film_id, 
    f.title
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
WHERE r.return_date IS NULL
ORDER BY f.title, r.customer_id;