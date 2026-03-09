 
USE economy_and_oil_price;

EXEC sp_rename 'Middle_East_Economic_Data_1990_2024_with_Oil', 'ME_Oil_Data';

-- Check column names,data types,and constraints to ensure data integrity.
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ME_Oil_Data'
ORDER BY ORDINAL_POSITION;

-- Average Income per Capita
-- Identifies the average GDP per person across the entire recorded timeline for each country.
SELECT
    Country,
    AVG(GDP_per_capita_current_USD) AS highest_average_income
FROM ME_Oil_Data
GROUP BY Country;

 
-- Summarizes the timeline for each country, showing the total years of data available and the start/end periods.
SELECT 
    Country, 
    COUNT(Year) AS Total_Years_Recorded,
    MIN(Year) AS Data_Starts,
    MAX(Year) AS Data_Ends
FROM ME_Oil_Data
GROUP BY Country
ORDER BY Total_Years_Recorded DESC;

 
-- Calculating  the average annual GDP growth and compares it to the average Brent Oil price during the same period.
SELECT 
    Country, 
    COUNT(Year) AS Record_Count_in_year,
    ROUND(AVG(GDP_growth_annual_pct), 2) AS Avg_Annual_Growth,
    ROUND(AVG(Brent_Oil_Price_USD_per_barrel), 2) AS Avg_Oil_Price_In_Period
FROM ME_Oil_Data
GROUP BY Country
ORDER BY Avg_Annual_Growth DESC;

 
-- Measuring the  economic instability using Standard Deviation ....
--to identify which countries face the most erratic growth patterns.
SELECT 
    Country,
    ROUND(AVG(GDP_growth_annual_pct), 2) AS Average_Growth,
    ROUND(STDEV(GDP_growth_annual_pct), 2) AS Growth_Volatility,
    COUNT(Year) AS Years_Analyzed
FROM ME_Oil_Data
GROUP BY Country
HAVING COUNT(Year) > 5
ORDER BY Growth_Volatility DESC;

 --consecutive years of negative GDP growth  for country
WITH RecessionData AS (
    SELECT 
        Country,
        [Year],
        GDP_growth_annual_pct,
        LAG(GDP_growth_annual_pct) OVER (PARTITION BY Country ORDER BY [Year]) AS Prev_Year_Growth
    FROM ME_Oil_Data
)
SELECT 
    Country,
    [Year] AS Year_of_Recession,
    GDP_growth_annual_pct AS Current_Growth,
    Prev_Year_Growth AS Previous_Growth
FROM RecessionData
WHERE GDP_growth_annual_pct < 0 
  AND Prev_Year_Growth < 0
ORDER BY Country, [Year];

 
-- Calculates total accumulated GDP growth over a 25+ year period to find the most consistent long-term growers.
SELECT 
    Country,
    ROUND(SUM(GDP_growth_annual_pct), 2) AS Cumulative_GDP_Growth,
    ROUND(AVG(GDP_growth_annual_pct), 2) AS Avg_Annual_Growth,
    COUNT(Year) AS Years_Recorded
FROM ME_Oil_Data
GROUP BY Country
HAVING COUNT(Year) >= 25 
ORDER BY Cumulative_GDP_Growth DESC;

 
-- Identifies years of extreme regional inflation and highlights the most severe single-country spikes.
SELECT 
    [Year],
    ROUND(AVG(Inflation_consumer_prices_annual_pct), 2) AS Regional_Avg_Inflation,
    COUNT(Country) AS Countries_Reporting,
    MAX(Inflation_consumer_prices_annual_pct) AS Highest_Single_Country_Inflation
FROM ME_Oil_Data
GROUP BY [Year]
ORDER BY Regional_Avg_Inflation DESC;

-- 10. Economic Personality & Stability Index
-- Categorizes nations into "Steady," "Normal," or "Volatile" based on their growth stability over 20+ years.
SELECT 
    Country,
    ROUND(AVG(GDP_growth_annual_pct), 2) AS Average_Growth,
    ROUND(STDEV(GDP_growth_annual_pct), 2) AS Growth_Stability_Index,
    CASE 
        WHEN STDEV(GDP_growth_annual_pct) < 1.0 THEN 'Steady Pulse (Extremely Stable)'
        WHEN STDEV(GDP_growth_annual_pct) BETWEEN 1.0 AND 2.0 THEN 'Normal (Diversified)'
        ELSE 'Volatile (The Roller Coaster)'
    END AS Economic_Personality,
    COUNT(Year) AS Total_Years
FROM ME_Oil_Data
GROUP BY Country
HAVING COUNT(Year) >= 20
ORDER BY Growth_Stability_Index ASC;

-- 11. Jobless Growth Analysis
-- Investigates the disconnect between GDP growth and employment by counting years 
--where growth was high >3% but unemployment remained high >10%.
SELECT 
    Country,
    ROUND(AVG(GDP_growth_annual_pct), 2) AS Avg_Growth,
    ROUND(AVG(Unemployment_total_pct), 2) AS Avg_Unemployment,
    COUNT(CASE WHEN GDP_growth_annual_pct > 3 AND Unemployment_total_pct > 10 THEN 1 END) AS Years_of_Jobless_Growth
FROM ME_Oil_Data
GROUP BY Country
ORDER BY Years_of_Jobless_Growth DESC;

---Exports vs. Imports
--  checking if country is a Net Exporter or Net Importer relative to its GDP.
SELECT 
    Country,
    ROUND(AVG(Exports_pct_GDP), 2) AS Avg_Exports,
    ROUND(AVG(Imports_pct_GDP), 2) AS Avg_Imports,
    ROUND(AVG(Exports_pct_GDP - Imports_pct_GDP), 2) AS Net_Trade_Balance
FROM ME_Oil_Data
GROUP BY Country
ORDER BY Net_Trade_Balance DESC;

---Foreign   Investment (FDI) Attractiveness
-- ranking countries by their ability to attract foreign capital as a percentage of their GDP.
SELECT 
    Country,
    ROUND(AVG(FDI_net_inflows_pct_GDP), 2) AS Avg_Foreign_Investment_pct,
    CASE 
        WHEN AVG(FDI_net_inflows_pct_GDP) > 5 THEN 'Global Favorite'
        WHEN AVG(FDI_net_inflows_pct_GDP) BETWEEN 2 AND 5 THEN 'Stable Interest'
        ELSE 'Developing Interest'
    END AS Investment_Status
FROM ME_Oil_Data
GROUP BY Country
ORDER BY Avg_Foreign_Investment_pct DESC;

----"Golden Years" of Regional Growth
-- Highlights the top 5 years where the Middle East as a whole experienced the strongest economic expansion.
SELECT TOP 5
    [Year],
    ROUND(AVG(GDP_growth_annual_pct), 2) AS Regional_Avg_Growth,
    ROUND(AVG(Brent_Oil_Price_USD_per_barrel), 2) AS Avg_Oil_Price_That_Year
FROM ME_Oil_Data
GROUP BY [Year]
ORDER BY Regional_Avg_Growth DESC;