-- Business Problems & Solutions

USE netflix_data_analysis;
SELECT  *
FROM netflex; 

-- 1. Count the number of Movies vs TV Shows

SELECT 
	type,
	COUNT(*)
FROM netflex
GROUP BY 1;

-- 2. Find the most common rating for movies and TV shows

SELECT DISTINCT type
FROM netflex;

WITH RatingCounts AS (
    SELECT 
        type,
        rating,
        COUNT(*) AS rating_count
    FROM netflex
    GROUP BY type, rating
),
RankedRatings AS (
    SELECT 
        type,
        rating,
        rating_count,
        RANK() OVER (PARTITION BY type ORDER BY rating_count DESC) AS rnk
    FROM RatingCounts
)
SELECT 
    type,
    rating AS most_frequent_rating
FROM RankedRatings
WHERE rnk = 1;

-- 3. List all movies released in a specific year (e.g., 2020)

SELECT *
FROM netflex
     WHERE type = 'Movie'
     AND  release_year = 2020;

-- 4. Find the top 5 countries with the most content on Netflix

SELECT 
    TRIM(SUBSTRING_INDEX(country, ',', 1)) AS country,     -- String spliting (Pehle comma tak ka text lega, baaki skip krega)
    COUNT(show_id) AS total_content
FROM netflex
WHERE country IS NOT NULL 
  AND country != ''                                    -- Jinke paas country hi nahi unhe ignore krna
GROUP BY TRIM(SUBSTRING_INDEX(country, ',', 1))        -- Remove Extra spaces
ORDER BY total_content DESC
LIMIT 5;

 
-- 5. Identify the longest movie
SELECT 
    MAX(duration) as longest_time
FROM netflex
WHERE duration IS NOT NULL 
  AND duration != ''   
-- GROUP BY 1
ORDER BY 1 DESC;
-- OR
SELECT title,
    MAX(duration) as longest_movie
FROM netflex
WHERE duration IS NOT NULL 
  AND duration != ''   
  GROUP BY 1
ORDER BY 2 DESC; 

-- OR

SELECT *
FROM netflex
WHERE type  ='Movie'
  AND duration = (SELECT MAX(duration) FROM netflex);


-- 6. Find content added in the last 5 years
 
 SELECT CURRENT_DATE - INTERVAL 5 YEAR;
 
 SELECT *
 FROM netflex 
 WHERE STR_TO_DATE (date_added,'%M %d, %Y') >= CURRENT_DATE - INTERVAL 5 YEAR;
 
 
 /* 
'January 01, 2020'  →  STR_TO_DATE(date_added, '%M %d, %Y')
'01-01-2020'        →  STR_TO_DATE(date_added, '%d-%m-%Y')
'2020-01-01'        →  Direct use , STR_TO_DATE ki zaroorat nahi   */


-- 7. Find all the movies/TV shows by director 'Rajiv Chilaka'!

SELECT *
FROM netflex
WHERE director = 'Rajiv Chilaka';   --  not use because exact match krta hai

SELECT *
FROM netflex
WHERE director LIKE '%Rajiv Chilaka%';     -- ye Pattern match krta hai 

-- 8. List all TV shows with more than 5 seasons 

SELECT *
FROM netflex
WHERE type = 'TV Show'
AND
CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) > 5;

 -- HOW to work
 /* EXAMPLE 
 duration = '8 Seasons'
               ↓
SUBSTRING_INDEX('8 Seasons', ' ', 1)   -- means ' ' (space) se pehle ka part lo
               ↓
            '8'   ← String
               ↓
CAST('8' AS UNSIGNED)    -- String ko Number mein convert krega 
               ↓
             8    ← Number
               ↓
           8 > 5  ← TRUE
 */

SELECT *
FROM netflex
WHERE type = 'TV Show' AND duration >= '6 Season';   -- string compression ho rha 

/*  problem 10 pr  
'8 Seasons' >= '6 Season'    (8 > 6 alphabetically)   correct 
'7 Seasons' >= '6 Season'    (7 > 6 alphabetically)   correct
'6 Seasons' >= '6 Season'    (equal)
'2 Seasons' >= '6 Season'    (2 < 6 alphabetically)   wrong 

-- Lekin ye WRONG result aayega :
'10 Seasons' >= '6 Season' wrong   (alphabetically match kr rha '1' < '6')  
                                Numeric mein 10 > 6 correct 
  
*/

 
-- 9. Count the number of content items in each genre

SELECT 
	UNNEST(STRING_TO_ARRAY(listed_in, ',')) as genre,
	COUNT(*) as total_content
FROM netflex
GROUP BY 1;


SELECT 
    TRIM(genre) AS genre,
    COUNT(*) AS total_content
FROM netflex,
JSON_TABLE(
    CONCAT('["', REPLACE(listed_in, ', ', '","'), '"]'),
    '$[*]' COLUMNS (genre VARCHAR(100) PATH '$')
) AS jt
GROUP BY TRIM(genre)
ORDER BY total_content DESC;


SELECT 
    show_id,
    listed_in,
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(listed_in, ',', n.n), ',', -1)) AS single_genre
FROM netflex
JOIN (
    SELECT 1 AS n UNION SELECT 2 UNION SELECT 3
    UNION SELECT 4 UNION SELECT 5 UNION SELECT 6
) AS n
ON CHAR_LENGTH(listed_in) - CHAR_LENGTH(REPLACE(listed_in, ',', '')) >= n.n - 1
ORDER BY show_id;

/* How to work 
listed_in = 'Dramas, Comedy, Kids TV'
                ↓
SUBSTRING_INDEX split karta hai:
n=1  →  'Dramas'
n=2  →  'Comedy'
n=3  →  'Kids TV 
## Expected Output  

        │ show_id │       listed_in          │ single_genre│
		    s1    │ Dramas, Comedy, Kids TV  │ Dramas       
		    s1    │ Dramas, Comedy, Kids TV  │ Comedy       
		    s1    │ Dramas, Comedy, Kids TV  │ Kids TV      
		    s2    │ Action, Thriller         │ Action       
		    s2    │ Action, Thriller         │ Thriller
        
*/
-- 10.Find each year and the average numbers of content release in India on netflix. return top 5 year with highest avg content release!

SELECT 
    country,
    release_year,
    COUNT(show_id) AS total_release,
    ROUND(
        COUNT(show_id) /
        (SELECT COUNT(show_id) 
         FROM netflex 
         WHERE country = 'India') * 100
    , 2) AS avg_release
FROM netflex
WHERE country = 'India'
GROUP BY country, release_year
ORDER BY avg_release DESC
LIMIT 5;

-- 11. List all movies that are documentaries  

 SELECT * FROM netflex
WHERE listed_in LIKE '%Documentaries';


-- 12. Find all content without a director
SELECT *
FROM netflex 
WHERE director = '';      -- Empty String = ''  -- Find only that row - jahan director column mein kuch likha hi nahi lekin cell exist karti hai

SELECT * FROM netflex
WHERE director IS NULL;   -- Find only that row - jahan director column mein **koi value hi nahi** — bilkul **khaali/absent** ho


-- 13. Find how many movies actor 'Salman Khan' appeared in last 15 years!


SELECT * FROM netflex
WHERE 
	cast LIKE '%Salman Khan%'
	AND 
	release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 15;
    
    -- OR 
 
SELECT * 
FROM netflex
WHERE 
    cast LIKE '%Salman Khan%'
    AND 
    release_year > YEAR(CURDATE()) - 15;

-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India.


SELECT 
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(cast, ',', n), ',', -1)) AS actor,
    COUNT(*) AS total_content
FROM netflex
JOIN (
    SELECT 1 n UNION SELECT 2 UNION SELECT 3
    UNION SELECT 4 UNION SELECT 5
) n ON n <= LENGTH(cast) - LENGTH(REPLACE(cast,',','')) + 1
WHERE country = 'India'
AND cast IS NOT NULL
GROUP BY actor
ORDER BY total_content DESC
LIMIT 10;




 /* 
 15.
 Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
 the description field. Label content containing these keywords as 'Bad' and all other 
 content as 'Good'. Count how many items fall into each category. */

SELECT 
    category,
    COUNT(*) AS total_content
FROM (
    SELECT 
        CASE 
            WHEN description LIKE '%kill%' 
            OR description LIKE '%violence%' 
            THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflex
) AS categorized_content
GROUP BY category
ORDER BY total_content DESC;


-- OR 

SELECT 
    category,
	type,
    title,
    COUNT(*) AS content_count
FROM (
    SELECT 
		*,
        CASE 
            WHEN description LIKE '%kill%' OR description LIKE '%violence%' THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflex
) AS categorized_content
GROUP BY 1,2,3
ORDER BY 2;

  
  
  
  
  
  
  
