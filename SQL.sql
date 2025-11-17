-- Exploratory Data Analysis

CREATE TABLE layoffs_staging
LIKE layoffs_data;

SELECT *
FROM layoffs_staging;

INSERT layoffs_staging
SELECT *
FROM layoffs_data;


SELECT *,
row_number() OVER(
PARTITION BY Company, Location_HQ, Industry, Laid_Off_Count, `Date`, Funds_Raised, Stage, Country, Percentage) AS ROW_NUM
FROM layoffs_staging;


WITH duplicate_cte AS
(
SELECT *,
row_number() OVER(
PARTITION BY Company, Location_HQ, Industry, Laid_Off_Count, `Date`, Funds_Raised, Stage, Country, Percentage) AS ROW_NUM
FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE ROW_NUM > 1;


SELECT *
FROM layoffs_staging
WHERE Company = 'Cazoo';


WITH duplicate_cte AS
(
SELECT *,
row_number() OVER(
PARTITION BY Company, Location_HQ, Industry, Laid_Off_Count, `Date`, Funds_Raised, Stage, Country, Percentage) AS ROW_NUM
FROM layoffs_staging
)
DELETE
FROM duplicate_cte
WHERE ROW_NUM > 1;

CREATE TABLE `layoffs_staging2` (
  `Company` text,
  `Location_HQ` text,
  `Industry` text,
  `Laid_Off_Count` text,
  `Date` text,
  `Funds_Raised` double DEFAULT NULL,
  `Stage` text,
  `Country` text,
  `Percentage` text,
  `ROW_NUM` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


SELECT *
FROM layoffs_staging2;

INSERT INTO layoffs_staging2
SELECT *,
row_number() OVER(
PARTITION BY Company, Location_HQ, Industry, Laid_Off_Count, `Date`, Funds_Raised, Stage, Country, Percentage) AS ROW_NUM
FROM layoffs_staging;

SET SQL_SAFE_UPDATES = 1;

SELECT *
FROM layoffs_staging2;

-- Standardizing Data
SET SQL_SAFE_UPDATES = 0;

SELECT Company,TRIM(Company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET Company = TRIM(Company);

SELECT DISTINCT Industry
FROM layoffs_staging2
ORDER BY 1;


SELECT DISTINCT Country
FROM layoffs_staging2
ORDER BY 1;

SELECT `Date`,
str_to_date(`Date`,'%Y-%m-%d')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `Date` = str_to_date(`Date`,'%Y-%m-%d');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `Date` DATE;

SELECT * 
FROM layoffs_staging2
WHERE Laid_Off_CounT = '' AND Percentage = '';


DELETE 
FROM layoffs_staging2
WHERE Laid_Off_CounT = '' AND Percentage = '';



SELECT * 
FROM layoffs_staging2;

ALTER TABLE layoffs_staging2
DROP column ROW_NUM;

SELECT MAX(Laid_Off_Count), MAX(Percentage)
FROM layoffs_staging2;

SELECT *
FROM layoffs_staging2
WHERE Percentage = 1.0
ORDER BY Funds_Raised DESC;

SELECT Company, SUM(Laid_Off_Count)
FROM layoffs_staging2
group by Company
ORDER BY 2 DESC;


SELECT MIN(`Date`),MAX(`Date`)
FROM layoffs_staging2;



SELECT Industry, SUM(Laid_Off_Count)
FROM layoffs_staging2
group by Industry
ORDER BY 2 DESC;


SELECT Country, SUM(Laid_Off_Count)
FROM layoffs_staging2
group by Country
ORDER BY 2 DESC;


SELECT `Date`, SUM(Laid_Off_Count)
FROM layoffs_staging2
group by `Date`
ORDER BY 1 DESC;


SELECT year(`Date`), SUM(Laid_Off_Count)
FROM layoffs_staging2
group by year(`Date`)
ORDER BY 1 DESC;


SELECT Stage, SUM(Laid_Off_Count)
FROM layoffs_staging2
group by Stage
ORDER BY 2 DESC;



SELECT Company, avg(Percentage)
FROM layoffs_staging2
group by Company
ORDER BY 2 DESC;



SELECT SUBSTRING(`Date`,1,7) AS `MONTH` ,SUM(Laid_Off_Count) 
FROM layoffs_staging2
WHERE SUBSTRING(`Date`,1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC;


WITH Rolling_Total AS
(
SELECT SUBSTRING(`Date`,1,7) AS `MONTH` ,SUM(Laid_Off_Count) AS total_off
FROM layoffs_staging2
WHERE SUBSTRING(`Date`,1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC
)
SELECT `MONTH`, total_off
 ,SUM(total_off) OVER(order by `MONTH`) AS rolling_total
FROM Rolling_Total;



SELECT Company, SUM(Laid_Off_Count)
FROM layoffs_staging2
group by Company
ORDER BY 2 DESC;


SELECT Company, year(`Date`), SUM(Laid_Off_Count)
FROM layoffs_staging2
group by Company, YEAR(`Date`)
ORDER BY 3 DESC;


SELECT Company, year(`Date`), SUM(Laid_Off_Count)
FROM layoffs_staging2
group by Company, YEAR(`Date`);


WITH Company_Year (Company, years, Laid_Off_Count) AS
(
SELECT Company, year(`Date`), SUM(Laid_Off_Count)
FROM layoffs_staging2
group by Company, YEAR(`Date`)
), Company_Year_Rank AS 
(SELECT *,
 dense_rank() OVER (PARTITION BY years	ORDER BY Laid_Off_Count DESC) AS RANKING
FROM Company_Year
)
SELECT *
FROM Company_Year_Rank
WHERE RANKING <= 5
;





