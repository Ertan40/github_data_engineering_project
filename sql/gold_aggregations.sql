-- Top 10 repositories by stars:
--SELECT TOP 10
    repository_id,
    snapshot_date,
    stargazers_count,
    forks_count
FROM gold.repository_snapshots
WHERE snapshot_date = (
    SELECT MAX(snapshot_date)
    FROM gold.repository_snapshots
)
ORDER BY stargazers_count DESC;

-- Which programming languages have the largest presence in our GitHub repository dataset:
SELECT
    COALESCE(r.language, 'Unknown'),
    COUNT(*) AS total_repositories,
    SUM(s.stargazers_count) AS total_stars,
    SUM(s.forks_count) AS total_forks,
    AVG(CAST(s.stargazers_count AS BIGINT)) AS avg_stars
FROM gold.repository_snapshots s
JOIN silver.repositories r
    ON r.repository_id = s.repository_id
WHERE s.snapshot_date = (
    SELECT MAX(snapshot_date)
    FROM gold.repository_snapshots
)
GROUP BY COALESCE(r.language, 'Unknown')
ORDER BY total_repositories DESC;

-- Daily star growth using LAG():
WITH daily_growth AS (
    SELECT repository_id, snapshot_date, stargazers_count,
        LAG(stargazers_count) OVER (
            PARTITION BY repository_id
            ORDER BY snapshot_date
        ) AS previous_stars
    FROM gold.repository_snapshots
)
SELECT repository_id, snapshot_date, stargazers_count, previous_stars, stargazers_count - previous_stars AS stars_growth
FROM daily_growth
WHERE previous_stars IS NOT NULL
ORDER BY stars_growth DESC;