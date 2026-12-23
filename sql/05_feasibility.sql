-- Step 3 Hard Constraints and Feasibility Masking
\set ON_ERROR_STOP on
SET search_path TO sdss, public;

-- Clear old results so this can be run again
TRUNCATE feasibility_constraints;

-- A lot has to pass both tests each need to be eitehr not open space and roof is big enough
INSERT INTO feasibility_constraints (unit_id, is_legally_eligible, is_physically_viable, exclusion_reason)
SELECT m.unit_id,
       COALESCE(p.landuse <> '09', TRUE)  AS is_legally_eligible,  -- false: open space [LandUse 09]
       m.raw_roof_area_sqft >= 3500       AS is_physically_viable, -- 3,500 sq ft = DEP green roof grant minimum
       CASE
         WHEN p.landuse = '09'              THEN 'Open space (LandUse 09)'
         WHEN m.raw_roof_area_sqft = 0      THEN 'No building'
         WHEN m.raw_roof_area_sqft < 3500   THEN 'Roof under 3,500 sq ft (DEP grant minimum)'
       END AS exclusion_reason
FROM unit_metrics AS m
LEFT JOIN raw_nyc.mappluto AS p ON p.bbl::bigint::text = m.unit_id;

-- Checks - lots per exclusion reason
SELECT COALESCE(exclusion_reason, 'FEASIBLE') AS result, COUNT(*) AS lots
FROM feasibility_constraints
GROUP BY 1
ORDER BY 2 DESC;

-- Feasible lots by land use - what kinds of buildings are left
SELECT p.landuse, COUNT(*) AS feasible_lots
FROM feasibility_constraints AS c
JOIN raw_nyc.mappluto AS p ON p.bbl::bigint::text = c.unit_id
WHERE c.is_legally_eligible AND c.is_physically_viable
GROUP BY 1 ORDER BY 2 DESC;
