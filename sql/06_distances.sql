-- Step 4 Raw measures: sewer complaints, green infrastructure and truck routes
-- All distances are in ft and start from the lot edge
\set ON_ERROR_STOP on
SET search_path TO sdss, public;

-- 311 sewer complaints within 250 ft of the lot
UPDATE unit_metrics AS m
SET raw_flood_exposure = (
  SELECT COUNT(*)
  FROM raw_nyc.sewer_311 AS s
  WHERE ST_DWithin(u.geom, s.geom, 250)
)
FROM spatial_units AS u
WHERE m.unit_id = u.unit_id;

-- Feet to nearest DEP green infrastructure
UPDATE unit_metrics AS m
SET raw_gi_distance_ft = n.dist
FROM spatial_units AS u
CROSS JOIN LATERAL (
  SELECT ST_Distance(u.geom, g.geom) AS dist
  FROM raw_nyc.dep_gi AS g
  ORDER BY u.geom <-> g.geom -- closest one first
  LIMIT 1
) AS n
WHERE m.unit_id = u.unit_id;

-- Feet to nearest truck route
UPDATE unit_metrics AS m
SET raw_network_distance = n.dist
FROM spatial_units AS u
CROSS JOIN LATERAL (
  SELECT ST_Distance(u.geom, t.geom) AS dist
  FROM raw_nyc.truck_routes AS t
  ORDER BY u.geom <-> t.geom -- closest one first
  LIMIT 1
) AS n
WHERE m.unit_id = u.unit_id;

-- Checks - feasible lots only
SELECT COUNT(*) AS feasible_lots,
       ROUND(AVG(m.raw_flood_exposure), 1)     AS avg_complaints_250ft,
       MAX(m.raw_flood_exposure)               AS max_complaints,
       ROUND(AVG(m.raw_gi_distance_ft))        AS avg_ft_to_gi,
       ROUND(AVG(m.raw_network_distance))      AS avg_ft_to_truck_route,
       COUNT(*) FILTER (WHERE m.raw_network_distance = 0) AS touching_truck_route
FROM unit_metrics AS m
JOIN feasibility_constraints AS c USING (unit_id)
WHERE c.is_legally_eligible AND c.is_physically_viable;
