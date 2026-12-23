-- Topology check on the tax lots - overlaps and duplicates
SET search_path TO sdss, public;

-- Pairs of lots that overlap by more than 1 sq ft
SELECT COUNT(*) AS overlapping_pairs,
       ROUND(SUM(ST_Area(ST_Intersection(a.geom, b.geom)))::numeric, 1) AS overlap_sqft
FROM spatial_units AS a
JOIN spatial_units AS b
  ON a.unit_id < b.unit_id -- count each pair once
 AND ST_Overlaps(a.geom, b.geom)
WHERE ST_Area(ST_Intersection(a.geom, b.geom)) > 1;

-- Lots with the exact same shape
SELECT COUNT(*) AS duplicate_pairs
FROM spatial_units AS a
JOIN spatial_units AS b
  ON a.unit_id < b.unit_id
 AND ST_Equals(a.geom, b.geom);
