-- Results for the 4 scenarios [WLC] and Fuzzy AND
SET search_path TO sdss, public;

-- Result 1: Mean score per scenario [WLC, Guide 4.3]
SELECT profile_id, COUNT(*) AS lots, ROUND(AVG(composite_suitability_score), 3) AS mean_score
FROM v_candidate_evaluations
WHERE is_feasible
GROUP BY profile_id
ORDER BY profile_id;

-- Result 2: Top 5 roofs per scenario
WITH ranked AS (
  SELECT profile_id, unit_id, unit_name, composite_suitability_score AS score,
         RANK() OVER (PARTITION BY profile_id ORDER BY composite_suitability_score DESC) AS rk
  FROM v_candidate_evaluations
  WHERE is_feasible
)
SELECT profile_id, rk, unit_name, unit_id, score
FROM ranked
WHERE rk <= 5
ORDER BY profile_id, rk;

-- Result 3 - How many of each top 5 are also in the Balanced top 5
WITH ranked AS (
  SELECT profile_id, unit_id,
         RANK() OVER (PARTITION BY profile_id ORDER BY composite_suitability_score DESC) AS rk
  FROM v_candidate_evaluations
  WHERE is_feasible
)
SELECT profile_id,
       COUNT(*) FILTER (WHERE unit_id IN (SELECT unit_id FROM ranked
                                          WHERE profile_id = 'balanced' AND rk <= 5)) AS shared_with_balanced
FROM ranked
WHERE rk <= 5
GROUP BY profile_id
ORDER BY profile_id;

-- Result 4 - Trade offs: what the top 50 roofs in each scenario deliver 
WITH ranked AS (
  SELECT v.profile_id, v.unit_id,
         RANK() OVER (PARTITION BY v.profile_id ORDER BY v.composite_suitability_score DESC) AS rk
  FROM v_candidate_evaluations v
  WHERE v.is_feasible
)
SELECT r.profile_id,
       ROUND(SUM(m.raw_runoff_gal))                       AS runoff_gal_top50, -- gallons in a 1-inch storm
       ROUND(SUM(m.raw_roof_area_sqft) / 43560, 1)        AS roof_acres_top50, -- 43,560 sq ft = 1 acre
       COUNT(*) FILTER (WHERE m.in_ibz)                   AS in_ibz,
       COUNT(*) FILTER (WHERE m.is_public)                AS public_lots,
       ROUND(AVG(m.raw_social_vulnerability), 1)          AS avg_dac_score,
       ROUND(AVG(m.raw_flood_exposure), 1)                AS avg_sewer_complaints
FROM ranked r
JOIN unit_metrics m USING (unit_id)
WHERE r.rk <= 50
GROUP BY r.profile_id
ORDER BY r.profile_id;

-- Result 5 - Fuzzy AND [Lab 7]: a lot is only as good as its lowest score
SELECT u.unit_name, u.unit_id,
       LEAST(m.score_environmental, m.score_mobility, m.score_social_equity, m.score_economic_cost) AS fuzzy_and,
       RANK() OVER (ORDER BY LEAST(m.score_environmental, m.score_mobility,
                                   m.score_social_equity, m.score_economic_cost) DESC) AS rk
FROM unit_metrics m
JOIN spatial_units u USING (unit_id)
JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable
ORDER BY rk
LIMIT 5;

-- Mean Fuzzy AND score
SELECT ROUND(AVG(LEAST(m.score_environmental, m.score_mobility, m.score_social_equity, m.score_economic_cost)), 3)
       AS fuzzy_and_mean
FROM unit_metrics m
JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable;
