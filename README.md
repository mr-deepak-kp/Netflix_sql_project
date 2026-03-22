# 🎬 Netflix Movies And TV Show Data Analysis Using SQL

![Last Commit](https://img.shields.io/github/last-commit/mr-deepak-kp/Netflix_sql_project)
![SQL](https://img.shields.io/badge/SQL-MySQL-blue)
![Level](https://img.shields.io/badge/Level-Intermediate--Advanced-green)
![Repo Size](https://img.shields.io/github/repo-size/mr-deepak-kp/Netflix_sql_project)
![Stars](https://img.shields.io/github/stars/mr-deepak-kp/Netflix_sql_project?style=social)
![Forks](https://img.shields.io/github/forks/mr-deepak-kp/Netflix_sql_project?style=social)

---
![](https://github.com/mr-deepak-kp/Netflix_sql_project/blob/main/logo.png)
---

## 📌 Project Overview

This project focuses on analyzing the **Netflix Movies and TV Shows** dataset using SQL to extract meaningful insights and solve real-world business problems.

The analysis includes content distribution, trends, genre insights, and actor-level analytics — helping understand Netflix's content strategy and regional investment patterns.

---

## 🎯 Objectives

- 📊 Analyze distribution of Movies vs TV Shows
- ⭐ Identify most common ratings per content type
- 📅 Explore content trends by release year and country
- 🎭 Analyze top actors, directors, and genres
- 🔍 Categorize content based on keyword signals
- 🌍 Surface regional content production insights

---

## 🧠 Skills Demonstrated

- SQL 
- Data Cleaning & Transformation   
- String Functions & Parsing    
- Window Functions   
- CTE — Common Table Expressions   
- JSON_TABLE (Advanced SQL)   
- Business Problem Solving    
- Data Analysis & Insights   

---

## 🏗️ Database Schema

```sql
CREATE DATABASE netflix_data_analysis;
USE netflix_data_analysis;

DROP TABLE IF EXISTS netflex;

CREATE TABLE netflex (
    show_id      VARCHAR(10),
    type         VARCHAR(10),
    title        VARCHAR(250),
    director     VARCHAR(550),
    cast         TEXT,
    country      VARCHAR(550),
    date_added   VARCHAR(55),
    release_year INT,
    rating       VARCHAR(15),
    duration     VARCHAR(15),
    listed_in    VARCHAR(250),
    description  TEXT
);
```

> 💡 `TEXT` is used for `cast` and `description` to handle large unbounded entries without truncation.

---

Execute all 15 queries from the section below. Each is self-contained and independently runnable.

---

## 📋 Business Problems & Solutions

### Q1. Count the Number of Movies vs TV Shows

```sql
SELECT 
    type,
    COUNT(*) AS total
FROM netflex
GROUP BY type;
```

**Objective:** Determine the distribution of content types on Netflix.

---

### Q2. Most Common Rating per Content Type

```sql
WITH RatingCounts AS (
    SELECT 
        type, rating,
        COUNT(*) AS rating_count
    FROM netflex
    GROUP BY type, rating
),
RankedRatings AS (
    SELECT 
        type, rating, rating_count,
        RANK() OVER (
            PARTITION BY type 
            ORDER BY rating_count DESC
        ) AS rnk
    FROM RatingCounts
)
SELECT type, rating AS most_frequent_rating
FROM RankedRatings
WHERE rnk = 1;
```

**Objective:** Identify the most frequently occurring rating for each content type.

---

### Q3. All Movies Released in 2020

```sql
SELECT * 
FROM netflex
WHERE release_year = 2020;
```

**Objective:** Retrieve all movies released in a specific year.

---

### Q4. Top 5 Countries by Content Volume

```sql
SELECT 
    TRIM(SUBSTRING_INDEX(country, ',', 1)) AS country,
    COUNT(show_id) AS total_content
FROM netflex
WHERE country IS NOT NULL
  AND country != ''
GROUP BY TRIM(SUBSTRING_INDEX(country, ',', 1))
ORDER BY total_content DESC
LIMIT 5;
```

**Objective:** Identify the 5 countries with the highest number of Netflix titles.

---

### Q5. Identify the Longest Movie

```sql
SELECT 
    title,
    MAX(duration) AS longest_movie
FROM netflex
WHERE duration IS NOT NULL
  AND duration != ''
GROUP BY title
ORDER BY longest_movie DESC;
```

**Objective:** Find the movie with the longest runtime in the dataset.

---

### Q6. Content Added in the Last 5 Years

```sql
SELECT *
FROM netflex 
WHERE STR_TO_DATE(date_added, '%M %d, %Y') 
      >= CURRENT_DATE() - INTERVAL 5 YEAR;
```

**Objective:** Retrieve all titles added to Netflix within the past 5 years.

---

### Q7. All Content by Director 'Rajiv Chilaka'

```sql
SELECT *
FROM netflex
WHERE director LIKE '%Rajiv Chilaka%';

-- Preferred over exact '=' — captures co-directed entries
```

**Objective:** List all content directed by Rajiv Chilaka.

---

### Q8. TV Shows with More Than 5 Seasons

```sql
SELECT *
FROM netflex
WHERE type = 'TV Show'
  AND CAST(
        SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED
      ) > 5;
```

**Objective:** Identify all long-running TV shows exceeding 5 seasons.

---

### Q9. Content Count per Genre

```sql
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
```

**Objective:** Count titles per genre. `JSON_TABLE` explodes comma-separated genre values into individual rows.

---

### Q10. Top 5 Years — Average Indian Content Releases

```sql
SELECT 
    country,
    release_year,
    COUNT(show_id) AS total_release,
    ROUND(
        COUNT(show_id) /
        (SELECT COUNT(show_id) FROM netflex 
         WHERE country = 'India') * 100
    , 2) AS avg_release
FROM netflex
WHERE country = 'India'
GROUP BY country, release_year
ORDER BY avg_release DESC
LIMIT 5;
```

**Objective:** Rank years by the average share of Indian content released on Netflix.

---

### Q11. All Documentary Movies

```sql
SELECT * 
FROM netflex
WHERE listed_in LIKE '%Documentaries%';
```

**Objective:** Retrieve all movies listed under the Documentaries genre.

---

### Q12. Content Without a Director

```sql
SELECT * 
FROM netflex
WHERE director IS NULL;
```

**Objective:** List all content entries where the director field is missing.

---

### Q13. Salman Khan Movies — Last 15 Years

```sql
SELECT * 
FROM netflex
WHERE 
    cast LIKE '%Salman Khan%'
    AND release_year > YEAR(CURDATE()) - 15;
```

**Objective:** Count movies featuring Salman Khan released in the last 15 years.

---

### Q14. Top 10 Actors in Indian Productions

```sql
SELECT 
    TRIM(SUBSTRING_INDEX(
        SUBSTRING_INDEX(cast, ',', n), ',', -1
    )) AS actor,
    COUNT(*) AS total_content
FROM netflex
JOIN (
    SELECT 1 n UNION SELECT 2 UNION SELECT 3
    UNION SELECT 4 UNION SELECT 5
) n ON n <= LENGTH(cast) 
         - LENGTH(REPLACE(cast,',','')) + 1
WHERE country = 'India'
  AND cast IS NOT NULL
GROUP BY actor
ORDER BY total_content DESC
LIMIT 10;
```

**Objective:** Surface the top 10 actors with the most appearances in Indian Netflix content.

---

### Q15. Categorize Content — 'Kill' & 'Violence' Keywords

```sql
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
```

**Objective:** Label content 'Bad' if the description contains 'kill' or 'violence', otherwise 'Good'. Return counts per category.

---

## 📊 Key Insights

- 🎬 Netflix has a higher proportion of **Movies** compared to TV Shows in the dataset
- ⭐ Certain ratings dominate specific content types, revealing clear **audience targeting patterns**
- 🌍 **India and the USA** contribute significantly to overall Netflix content production
- 🎭 Popular actors and genres can be identified using **SQL string transformations**
- 🔍 Keyword-based categorization helps profile **content sensitivity and tone** at scale

---

## 📌 Future Improvements

- [ ] Build interactive dashboard using **Power BI / Tableau**
- [ ] Perform **sentiment analysis** on content descriptions
- [ ] Add **recommendation system** logic using similarity scoring
- [ ] Optimize queries using **indexing** and execution plan analysis

---


## 🚀 How to Run the Project

**1. Clone the repository**

```bash
git clone https://github.com/mr-deepak-kp/Netflix_sql_project.git
```

👉 [Open Repository on GitHub](https://github.com/mr-deepak-kp/Netflix_sql_project)

**2. Download the dataset from Kaggle**

[📥 Netflix Movies and TV Shows — shivamb/netflix-shows](https://www.kaggle.com/datasets/shivamb/netflix-shows)

**3. Create the database and table**

Run the schema SQL above inside MySQL Workbench or your SQL client.

**4. Run the analysis queries**

---

## 🤝 Connect With Me

[![GitHub](https://img.shields.io/badge/GitHub-mr--deepak--kp-181717?style=for-the-badge&logo=github)](https://github.com/mr-deepak-kp)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-deepak--kumar--prasad-0A66C2?style=for-the-badge&logo=linkedin)](https://www.linkedin.com/in/deepak-kumar-prasad/)

---

*Data Analysis Project · MySQL · Kaggle Dataset*
