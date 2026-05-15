USE NetflixDB;
GO

WITH ExplodedData AS (
    SELECT 
        show_id,
        type,
        -- ジャンル名に 'Reality TV' が含まれるか判定 (1ならReality TV)
        CASE 
            WHEN listed_in LIKE '%Reality TV%' THEN 'Reality TV'
            ELSE 'Other Genres'
        END AS genre_group,
        TRIM(value) AS single_country,
        release_year,
        TRY_CAST(RIGHT(RTRIM(date_added), 4) AS INT) AS year_added
    FROM 
        Netflix_titles
    CROSS APPLY STRING_SPLIT(country, ',')
    WHERE 
        country IS NOT NULL AND country <> ''
)

SELECT 
    single_country AS country,
    genre_group,
    COUNT(*) AS total_content,
    -- 新作数 (配信年 - 制作年 <= 1)
    SUM(CASE WHEN (year_added - release_year) <= 1 THEN 1 ELSE 0 END) AS new_content_count,
    -- 新作比率 (%)
    ROUND(CAST(SUM(CASE WHEN (year_added - release_year) <= 1 THEN 1 ELSE 0 END) AS FLOAT) 
          / COUNT(*) * 100, 1) AS new_content_rate
FROM 
    ExplodedData
-- 日本や主要国に絞って比較すると面白いです
WHERE 
    single_country IN ('Japan', 'United States', 'South Korea', 'United Kingdom','Germany')
GROUP BY 
    single_country, 
    genre_group
ORDER BY 
    country, 
    new_content_rate DESC;