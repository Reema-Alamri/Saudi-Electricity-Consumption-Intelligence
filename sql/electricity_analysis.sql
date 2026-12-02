-- =====================================================================
-- Saudi Electricity Consumption Intelligence - SQL Analysis
-- Database : saudi_electricity.db (SQLite)
-- Tables   : electricity_sales (Region, Sector, Electricity_Sold_GWh) - 2024
--            sector_consumption (Year, Sector, Consumption_GWh, ...)  - 2021-2024
-- =====================================================================


-- Query 1: Regional sales, share of national total, and rank
SELECT
    Region,
    SUM(Electricity_Sold_GWh)                                              AS Total_Sold_GWh,
    ROUND(SUM(Electricity_Sold_GWh) * 100.0
          / SUM(SUM(Electricity_Sold_GWh)) OVER (), 2)                     AS Share_Percent,
    RANK() OVER (ORDER BY SUM(Electricity_Sold_GWh) DESC)                  AS Sales_Rank
FROM electricity_sales
GROUP BY Region
ORDER BY Sales_Rank;


-- Query 2: Regional concentration - cumulative share of the top 3 regions
WITH regional AS (
    SELECT Region, SUM(Electricity_Sold_GWh) AS Total_Sold_GWh
    FROM electricity_sales
    GROUP BY Region
),
ranked AS (
    SELECT
        Region,
        Total_Sold_GWh,
        RANK() OVER (ORDER BY Total_Sold_GWh DESC)  AS Sales_Rank,
        SUM(Total_Sold_GWh) OVER ()                 AS National_Total
    FROM regional
)
SELECT
    ROUND(SUM(Total_Sold_GWh) * 100.0 / MAX(National_Total), 2) AS Top3_Share_Percent
FROM ranked
WHERE Sales_Rank <= 3;


-- Query 3: Industrial share of sales by region
SELECT
    Region,
    SUM(CASE WHEN Sector = 'Industrial' THEN Electricity_Sold_GWh ELSE 0 END) AS Industrial_GWh,
    SUM(Electricity_Sold_GWh)                                                 AS Total_Sold_GWh,
    ROUND(SUM(CASE WHEN Sector = 'Industrial' THEN Electricity_Sold_GWh ELSE 0 END)
          * 100.0 / SUM(Electricity_Sold_GWh), 2)                            AS Industrial_Share_Percent
FROM electricity_sales
GROUP BY Region
ORDER BY Industrial_Share_Percent DESC;


-- Query 4: Dominant sector in each region (top 5 regions by sales)
WITH sector_rank AS (
    SELECT
        Region,
        Sector,
        Electricity_Sold_GWh,
        ROW_NUMBER() OVER (PARTITION BY Region
                           ORDER BY Electricity_Sold_GWh DESC)  AS rn,
        SUM(Electricity_Sold_GWh) OVER (PARTITION BY Region)    AS Region_Total
    FROM electricity_sales
)
SELECT
    Region,
    Region_Total                                                  AS Total_Sold_GWh,
    Sector                                                        AS Dominant_Sector,
    ROUND(Electricity_Sold_GWh * 100.0 / Region_Total, 2)         AS Dominant_Sector_Share_Percent
FROM sector_rank
WHERE rn = 1
ORDER BY Region_Total DESC
LIMIT 5;


-- Query 5: Year-over-year growth by sector (LAG)
WITH yoy AS (
    SELECT
        Sector,
        Year,
        Consumption_GWh,
        LAG(Consumption_GWh) OVER (PARTITION BY Sector ORDER BY Year) AS Prev_Year_GWh
    FROM sector_consumption
)
SELECT
    Sector,
    Year,
    Consumption_GWh,
    ROUND(Consumption_GWh - Prev_Year_GWh, 2)                         AS Change_GWh,
    ROUND((Consumption_GWh - Prev_Year_GWh) * 100.0 / Prev_Year_GWh, 2) AS YoY_Growth_Percent
FROM yoy
WHERE Prev_Year_GWh IS NOT NULL
ORDER BY Sector, Year;


-- Query 6: 2021-2024 growth by sector - percentage vs absolute change
WITH bounds AS (
    SELECT
        Sector,
        SUM(CASE WHEN Year = 2021 THEN Consumption_GWh END) AS GWh_2021,
        SUM(CASE WHEN Year = 2024 THEN Consumption_GWh END) AS GWh_2024
    FROM sector_consumption
    GROUP BY Sector
)
SELECT
    Sector,
    GWh_2021,
    GWh_2024,
    ROUND(GWh_2024 - GWh_2021, 2)                              AS Change_GWh,
    ROUND((GWh_2024 - GWh_2021) * 100.0 / GWh_2021, 2)         AS Growth_Percent,
    RANK() OVER (ORDER BY (GWh_2024 - GWh_2021) * 1.0 / GWh_2021 DESC) AS Rank_By_Percent,
    RANK() OVER (ORDER BY (GWh_2024 - GWh_2021) DESC)                  AS Rank_By_Absolute
FROM bounds
ORDER BY Rank_By_Percent;


-- Query 7: Each sector's contribution to the 2024 national increase
WITH yoy AS (
    SELECT
        Sector,
        Year,
        Consumption_GWh - LAG(Consumption_GWh) OVER (PARTITION BY Sector ORDER BY Year) AS Change_GWh
    FROM sector_consumption
)
SELECT
    Sector,
    ROUND(Change_GWh, 2)                                           AS Change_2024_GWh,
    ROUND(Change_GWh * 100.0 / SUM(Change_GWh) OVER (), 2)         AS Share_Of_National_Increase_Percent
FROM yoy
WHERE Year = 2024
ORDER BY Change_GWh DESC;


-- Query 8: Reconciliation - regional sales (2024) vs national consumption (2024)
SELECT
    (SELECT SUM(Electricity_Sold_GWh) FROM electricity_sales)                   AS Regional_Sales_GWh,
    (SELECT SUM(Consumption_GWh) FROM sector_consumption WHERE Year = 2024)     AS National_Consumption_GWh,
    ROUND((SELECT SUM(Consumption_GWh) FROM sector_consumption WHERE Year = 2024)
        - (SELECT SUM(Electricity_Sold_GWh) FROM electricity_sales), 2)         AS Difference_GWh,
    ROUND(ABS((SELECT SUM(Consumption_GWh) FROM sector_consumption WHERE Year = 2024)
        - (SELECT SUM(Electricity_Sold_GWh) FROM electricity_sales)) * 100.0
        / (SELECT SUM(Consumption_GWh) FROM sector_consumption WHERE Year = 2024), 3) AS Difference_Percent;
