USE sql_practice;
SELECT COUNT(*) FROM mental_health;
SELECT Age, Gender, Anxiety_Score
FROM mental_health
WHERE Anxiety_Score >= 15
  AND Employment_Status IN ('Student', 'Unemployed')
ORDER BY Anxiety_Score DESC
LIMIT 10;

SELECT Gender,
       COUNT(*) AS people,
       ROUND(AVG(Anxiety_Score), 2) AS avg_anxiety
FROM mental_health
GROUP BY Gender
HAVING COUNT(*) > 50
ORDER BY people DESC;

CREATE TABLE education (level TEXT, level_order INTEGER);
INSERT INTO education VALUES
  ('High School', 1), ('Bachelor''s', 2),
  ('Master''s', 3), ('PhD', 4);
  
  SELECT m.Age, m.Education_Level, e.level_order
FROM mental_health AS m
LEFT JOIN education AS e
  ON m.Education_Level = e.level;

SELECT COUNT(*)
FROM mental_health
WHERE Anxiety_Score > (SELECT AVG(Anxiety_Score) FROM mental_health);

WITH by_gender AS (
  SELECT Gender, AVG(Depression_Score) AS avg_dep
  FROM mental_health
  GROUP BY Gender
)
SELECT * FROM by_gender WHERE avg_dep > 11;
SELECT Gender,
       Age,
       Anxiety_Score,
       RANK() OVER (PARTITION BY Gender
                    ORDER BY Anxiety_Score DESC) AS anxiety_rank
FROM mental_health
ORDER BY Gender, anxiety_rank;

SELECT Gender, Anxiety_Score,
       AVG(Anxiety_Score) OVER (PARTITION BY Gender) AS gender_avg
FROM mental_health;

SELECT Age, Anxiety_Score,
       ROW_NUMBER() OVER (ORDER BY Anxiety_Score DESC) AS row_num,
       RANK()       OVER (ORDER BY Anxiety_Score DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY Anxiety_Score DESC) AS dense_rnk
FROM mental_health;

WITH ranked AS (
  SELECT Gender, Age, Depression_Score,
         ROW_NUMBER() OVER (PARTITION BY Gender
                            ORDER BY Depression_Score DESC) AS rn
  FROM mental_health
)
SELECT * FROM ranked WHERE rn <= 3;

WITH s AS (
  SELECT Sleep_Group, COUNT(*) AS people
  FROM mental_health
  GROUP BY Sleep_Group
)
SELECT Sleep_Group, people,
       SUM(people) OVER (ORDER BY people DESC) AS running_total,
       LAG(people) OVER (ORDER BY people DESC) AS previous_group
FROM s;

-- F1: 569
SELECT COUNT(*) FROM mental_health WHERE Gender = 'Female';
-- F2: 66
SELECT COUNT(*) FROM mental_health
WHERE Education_Level = 'Bachelor''s' AND Employment_Status = 'Student';
-- F3: 448
SELECT COUNT(*) FROM mental_health WHERE Sleep_Hours < 6;

-- G1: Bachelor's 214, 11.04 | High School 242, 10.68 | Master's 242, 10.77
--     Other 240, 10.64 | PhD 262, 10.31
SELECT Education_Level, COUNT(*), ROUND(AVG(Depression_Score), 2)
FROM mental_health GROUP BY Education_Level;
-- G2: Master's Employed 70, Other Employed 70, PhD Employed 72, PhD Retired 70
SELECT Education_Level, Employment_Status, COUNT(*)
FROM mental_health
GROUP BY Education_Level, Employment_Status
HAVING COUNT(*) >= 70;
-- G3: 6 to 8 = 560, Over 8 = 192, Under 6 = 448
SELECT Sleep_Group, COUNT(*) FROM mental_health GROUP BY Sleep_Group;

-- J1: 960
SELECT COUNT(*) FROM mental_health m
JOIN education e ON m.Education_Level = e.level;
-- J2: 240
SELECT COUNT(*) FROM mental_health m
LEFT JOIN education e ON m.Education_Level = e.level
WHERE e.level IS NULL;
-- J3: 10.62, 10.65, 10.18, 10.29
SELECT e.level, ROUND(AVG(m.Anxiety_Score), 2)
FROM mental_health m
JOIN education e ON m.Education_Level = e.level
GROUP BY e.level, e.level_order
ORDER BY e.level_order;

-- S1: Bachelor's, High School, Other
SELECT Education_Level, AVG(Anxiety_Score)
FROM mental_health GROUP BY Education_Level
HAVING AVG(Anxiety_Score) > (SELECT AVG(Anxiety_Score) FROM mental_health);
-- S2: Female, 569
WITH g AS (SELECT Gender, COUNT(*) AS n FROM mental_health GROUP BY Gender)
SELECT * FROM g WHERE n = (SELECT MAX(n) FROM g);

-- W1: Female 47.4, Male 43.3, Non-Binary 7.5, Other 1.8
SELECT Gender,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM mental_health GROUP BY Gender;

-- W2 and W3: Bachelor's, Master's, High School, Other, PhD
-- changes: NULL, -0.26, -0.09, -0.04, -0.32
WITH e AS (
  SELECT Education_Level, AVG(Depression_Score) AS d
  FROM mental_health GROUP BY Education_Level
)
SELECT Education_Level, ROUND(d, 2) AS avg_dep,
       RANK() OVER (ORDER BY d DESC) AS rnk,
       ROUND(d - LAG(d) OVER (ORDER BY d DESC), 2) AS diff
FROM e ORDER BY rnk;

-- W4: Bachelor's Student 66, High School Unemployed 66,
--     Master's Employed 70, Other Employed 70, PhD Employed 72
WITH c AS (
  SELECT Education_Level, Employment_Status, COUNT(*) AS n
  FROM mental_health GROUP BY Education_Level, Employment_Status
), r AS (
  SELECT *, RANK() OVER (PARTITION BY Education_Level ORDER BY n DESC) AS rnk
  FROM c
)
SELECT * FROM r WHERE rnk = 1;

-- W5: for example, Bachelor's Student is 30.8
SELECT Education_Level, Employment_Status,
       ROUND(100.0 * COUNT(*) /
             SUM(COUNT(*)) OVER (PARTITION BY Education_Level), 1) AS pct
FROM mental_health
GROUP BY Education_Level, Employment_Status;

-- W6: 448, 1008, 1200
WITH s AS (
  SELECT Sleep_Group, COUNT(*) AS n,
         CASE Sleep_Group WHEN 'Under 6' THEN 1
                          WHEN '6 to 8' THEN 2 ELSE 3 END AS pos
  FROM mental_health GROUP BY Sleep_Group
)
SELECT Sleep_Group, SUM(n) OVER (ORDER BY pos) AS running_total
FROM s ORDER BY pos;

-- W7: 300 in each bucket
WITH b AS (
  SELECT NTILE(4) OVER (ORDER BY Stress_Level) AS bucket FROM mental_health
)
SELECT bucket, COUNT(*) FROM b GROUP BY bucket;

-- W8: 8 rows. Ties are broken arbitrarily; use DENSE_RANK to keep them.
WITH r AS (
  SELECT Employment_Status, Age, Anxiety_Score,
         ROW_NUMBER() OVER (PARTITION BY Employment_Status
                            ORDER BY Anxiety_Score DESC) AS rn
  FROM mental_health
)
SELECT * FROM r WHERE rn <= 2;
SELECT COUNT(*) FROM sql_practice.vw_mental_health;