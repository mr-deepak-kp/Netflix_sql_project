-- Netflex Data analysis 
CREATE DATABASE netflix_data_analysis;

USE netflix_data_analysis;
DROP TABLE IF EXISTS netflex;
CREATE TABLE netflex(
     show_id VARCHAR(10),
     type VARCHAR(10),
     title VARCHAR(150),
     director VARCHAR(230),
     cast VARCHAR(1000),
     country VARCHAR(150),
     date_added VARCHAR(50),
     release_year INT,
     rating VARCHAR(15),
     duration VARCHAR(15),
     listed_in VARCHAR(25),
     description VARCHAR(300)
);
SELECT * FROM netflex;

-- For increse length of Datatype
ALTER TABLE netflex
MODIFY COLUMN listed_in VARCHAR(100);

ALTER TABLE netflex
MODIFY COLUMN cast TEXT;

ALTER TABLE netflex
MODIFY COLUMN description TEXT;


TRUNCATE TABLE netflex;

-- Data inport USING normal cmd line not mysql cmd because(MySQL 8.0 Command Line --local-infile=1 flag support nahi karta!) 
-- MySQL 8.0 Command Line Client ek pre-configured shortcut hai jisme extra login flags add nahi ho sakte — isliye --local-infile=1 wahan kaam nahi karta.
-- Normal CMD me aap full control ke saath login karte hai! 

USE netflix_data_analysis;
LOAD DATA LOCAL INFILE 'C:/Users/dkraz/OneDrive/Desktop/Netflix_data_analysis/archive/netflix_titles.csv'
INTO TABLE netflex
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) as 'Total Content' 
FROM netflex;














































































































