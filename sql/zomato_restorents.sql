SELECT * FROM techpanda_assignment.zomato_restaurants;

SELECT COUNT(*) AS total_rows 
FROM zomato_restaurants;

# Top 10 primary cuisines by average rating (among listings with at least 100 votes)
SELECT 
	primary_cuisine,
    COUNT(*) AS listing_count,
    ROUND(AVG(rate),2) AS avg_rating,
    ROUND(AVG(approx_cost_for_two),2) AS avg_cost_for_two
FROM zomato_restaurants
WHERE votes >= 100
GROUP BY primary_cuisine
ORDER BY avg_rating DESC, avg_cost_for_two DESC
LIMIT 10;


# Online ordering vs. table booking breakdown
SELECT
	online_order, book_table,
    COUNT(*) AS listing_count,
    ROUND(AVG(rate),2) AS avg_rating,
    ROUND(AVG(approx_cost_for_two),2) AS avg_cost_for_two
FROM zomato_restaurants
GROUP BY online_order, book_table
ORDER BY listing_count DESC;


# Top 15 locations by listing count, average rating, and total votes
SELECT 
	location,
    COUNT(*) AS listing_count,
    ROUND(AVG(rate),2) AS avg_rating,
    SUM(votes) AS total_votes
FROM zomato_restaurants
GROUP BY location
HAVING total_votes >= 100
ORDER BY listing_count DESC, avg_rating DESC
LIMIT 15;


# Compare average cost and rating across service types (listed_in_type)
SELECT
    listed_in_type,
    COUNT(*) AS listings,
    ROUND(AVG(rate), 2) AS avg_rating,
    ROUND(AVG(approx_cost_for_two), 0) AS avg_cost,
    SUM(votes) AS total_votes
FROM zomato_restaurants
GROUP BY listed_in_type
ORDER BY listings DESC;


# Price tier distribution and performance
SELECT
    CASE
        WHEN approx_cost_for_two < 300 THEN 'Budget (< 300)'
        WHEN approx_cost_for_two BETWEEN 300 AND 700 THEN 'Mid-Range (300 - 700)'
        WHEN approx_cost_for_two BETWEEN 701 AND 1500 THEN 'Upscale (701 - 1500)'
        ELSE 'Fine / Premium (> 1500)'
    END AS cost_tier,
    COUNT(*) AS listings,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_listings,
    ROUND(AVG(rate), 2) AS avg_rating,
    ROUND(AVG(votes), 0) AS avg_votes
FROM zomato_restaurants
GROUP BY cost_tier
ORDER BY avg_rating DESC;


# High-rated, high-engagement "crowd favorites" (rating >= 4.2 and votes >= 500)
SELECT
    name,
    location,
    primary_cuisine,
    primary_rest_type,
    rate,
    votes,
    approx_cost_for_two,
    online_order,
    book_table
FROM zomato_restaurants
WHERE rate >= 4.2
  AND votes >= 500
ORDER BY votes DESC, rate DESC
LIMIT 25;



