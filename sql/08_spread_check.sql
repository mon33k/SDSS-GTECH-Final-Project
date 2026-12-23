-- Spread of each raw measure on feasible lots to see outliers before scoring 
SET search_path TO sdss, public;

-- Min, median, 90th and 95th percentile, max
SELECT 'runoff_gal' AS measure,
       MIN(raw_runoff_gal) AS min,
       PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY raw_runoff_gal) AS median,
       PERCENTILE_CONT(0.9)  WITHIN GROUP (ORDER BY raw_runoff_gal) AS p90,
       PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY raw_runoff_gal) AS p95,
       MAX(raw_runoff_gal) AS max
FROM unit_metrics m JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable
UNION ALL
SELECT 'sewer_complaints', MIN(raw_flood_exposure),
       PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY raw_flood_exposure),
       PERCENTILE_CONT(0.9)  WITHIN GROUP (ORDER BY raw_flood_exposure),
       PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY raw_flood_exposure),
       MAX(raw_flood_exposure)
FROM unit_metrics m JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable
UNION ALL
SELECT 'gi_distance_ft', MIN(raw_gi_distance_ft),
       PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY raw_gi_distance_ft),
       PERCENTILE_CONT(0.9)  WITHIN GROUP (ORDER BY raw_gi_distance_ft),
       PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY raw_gi_distance_ft),
       MAX(raw_gi_distance_ft)
FROM unit_metrics m JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable
UNION ALL
SELECT 'truck_distance_ft', MIN(raw_network_distance),
       PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY raw_network_distance),
       PERCENTILE_CONT(0.9)  WITHIN GROUP (ORDER BY raw_network_distance),
       PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY raw_network_distance),
       MAX(raw_network_distance)
FROM unit_metrics m JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable
UNION ALL
SELECT 'building_age', MIN(raw_building_age), -- builds cost
       PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY raw_building_age), 
       PERCENTILE_CONT(0.9)  WITHIN GROUP (ORDER BY raw_building_age),
       PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY raw_building_age),
       MAX(raw_building_age)
FROM unit_metrics m JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable;

--Feasible lots with no year built and public lots
SELECT COUNT(*) FILTER (WHERE raw_building_age IS NULL) AS age_unknown,
       COUNT(*) FILTER (WHERE is_public)                AS public_lots
FROM unit_metrics m JOIN feasibility_constraints c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable;
