-- Step 4 - Standardized Utility Scores from 0 = worst, 1 = best [Guide 4.1]
\set ON_ERROR_STOP on
SET search_path TO sdss, public;

-- Min and max of each measure on feasible lots only
-- Runoff and sewer use a cap so a few very large values do not squash or zero out the rest
CREATE TEMP TABLE stats AS
SELECT MIN(m.raw_runoff_gal)           AS run_min,
       27154.0                         AS run_cap, -- gallons, one DEP managed acre
       0.0                             AS sew_min,
       18.0                            AS sew_cap, -- complaints, 95th percentile
       MIN(m.raw_gi_distance_ft)       AS gi_min,   MAX(m.raw_gi_distance_ft)       AS gi_max,
       MIN(m.raw_network_distance)     AS tr_min,   MAX(m.raw_network_distance)     AS tr_max,
       MIN(m.raw_social_vulnerability) AS dac_min,  MAX(m.raw_social_vulnerability) AS dac_max,
       MIN(m.raw_building_age)         AS age_min,  MAX(m.raw_building_age)         AS age_max,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY m.raw_building_age)::numeric AS age_median -- fills in for unknown age
FROM unit_metrics m
JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable;

SELECT * FROM stats;

-- ADDED [green roof]- 3 parts of the environmental score
-- More runoff, more complaints and farther from green infrastructure = higher score
UPDATE unit_metrics AS m
SET s_runoff = ROUND((LEAST(m.raw_runoff_gal, s.run_cap)     - s.run_min) / (s.run_cap - s.run_min), 3),
    s_sewer  = ROUND((LEAST(m.raw_flood_exposure, s.sew_cap) - s.sew_min) / (s.sew_cap - s.sew_min), 3),
    s_gi_gap = ROUND((m.raw_gi_distance_ft - s.gi_min) / (s.gi_max - s.gi_min), 3)
FROM stats AS s, feasibility_constraints AS c
WHERE c.unit_id = m.unit_id
  AND c.is_legally_eligible AND c.is_physically_viable;

-- The Guide's 4 scores, each part inside a score counts equally
-- Environmental = runoff, sewer complaints and green infrastructure gap
-- Mobility = far from truck routes, not in an IBZ, not industrial
-- Social equity = higher DAC score
-- Economic cost = public lot and newer building
UPDATE unit_metrics AS m
SET score_environmental = ROUND((m.s_runoff + m.s_sewer + m.s_gi_gap) / 3, 3),
    score_mobility      = ROUND((
                            (m.raw_network_distance - s.tr_min) / (s.tr_max - s.tr_min)
                          + CASE WHEN m.in_ibz        THEN 0 ELSE 1 END
                          + CASE WHEN m.is_industrial THEN 0 ELSE 1 END
                          ) / 3, 3),
    score_social_equity = ROUND((m.raw_social_vulnerability - s.dac_min) / (s.dac_max - s.dac_min), 3),
    score_economic_cost = ROUND((
                            CASE WHEN m.is_public THEN 1 ELSE 0 END
                          + (s.age_max - COALESCE(m.raw_building_age, s.age_median)) / (s.age_max - s.age_min)
                          ) / 2, 3),
    last_computed = now()
FROM stats AS s, feasibility_constraints AS c
WHERE c.unit_id = m.unit_id
  AND c.is_legally_eligible AND c.is_physically_viable;

-- Checks - averages, and missing should be 0
SELECT COUNT(*) AS scored_lots,
       ROUND(AVG(score_environmental), 3) AS avg_env,
       ROUND(AVG(score_mobility), 3)      AS avg_mob,
       ROUND(AVG(score_social_equity), 3) AS avg_equity,
       ROUND(AVG(score_economic_cost), 3) AS avg_cost,
       COUNT(*) FILTER (WHERE score_environmental IS NULL OR score_mobility IS NULL
                         OR score_social_equity IS NULL OR score_economic_cost IS NULL) AS missing
FROM unit_metrics m
JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable;
