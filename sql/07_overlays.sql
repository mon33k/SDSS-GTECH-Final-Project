-- Step 4 - Raw measures: Industrial Business Zones and DAC score
\set ON_ERROR_STOP on
SET search_path TO sdss, public;

-- Start every lot as not in an IBZ
UPDATE unit_metrics SET in_ibz = FALSE;

-- Mark lots whose inside point is in an IBZ
UPDATE unit_metrics AS m
SET in_ibz = TRUE
FROM spatial_units AS u, raw_nyc.ibz AS z
WHERE m.unit_id = u.unit_id
  AND ST_Intersects(z.geom, ST_PointOnSurface(u.geom));

--Copy each tract's NYS DAC combined score onto the lots inside it
UPDATE unit_metrics AS m
SET raw_social_vulnerability = NULLIF(d.combined_score, '')::numeric -- no score = NULL
FROM spatial_units AS u, raw_nyc.dac_2023 AS d
WHERE m.unit_id = u.unit_id
  AND ST_Intersects(d.geom, ST_PointOnSurface(u.geom));

-- Checks: feasible lots only
SELECT COUNT(*)                                                    AS feasible_lots,
       COUNT(*) FILTER (WHERE m.in_ibz)                            AS in_ibz,
       COUNT(*) FILTER (WHERE m.is_industrial)                     AS industrial,
       COUNT(*) FILTER (WHERE m.raw_social_vulnerability IS NULL)  AS no_dac_score,
       ROUND(MIN(m.raw_social_vulnerability), 2)                   AS dac_min,
       ROUND(MAX(m.raw_social_vulnerability), 2)                   AS dac_max,
       ROUND(AVG(m.raw_social_vulnerability), 2)                   AS dac_avg
FROM unit_metrics AS m
JOIN feasibility_constraints AS c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable;
