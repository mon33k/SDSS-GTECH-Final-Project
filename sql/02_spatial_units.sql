-- Step 2 - Primary Spatial Units = MapPLUTO tax lots in the study area
\set ON_ERROR_STOP on
SET search_path TO sdss, public;

-- Study boundary = 2 NTAs merged into one shape
DROP TABLE IF EXISTS study_area;
CREATE TABLE study_area AS
SELECT 'BK0101 Greenpoint + BK0104 East Williamsburg'::text AS name,
       ST_Multi(ST_Union(geom))::geometry(MultiPolygon, 2263) AS geom
FROM raw_nyc.nta2020
WHERE nta2020 IN ('BK0101', 'BK0104');

--Tax lots whose inside point is in the study area
INSERT INTO spatial_units (unit_id, unit_name, unit_type, borough_code, area_sqft, geom)
SELECT DISTINCT ON (p.bbl)  -- one row per BBL
       p.bbl::bigint::text, -- BBL as text with no decimals
       p.address,
       'parcel',
       'BK',
       ROUND(ST_Area(p.geom)::numeric, 2), -- lot area in sq ft
       p.geom
FROM raw_nyc.mappluto AS p
JOIN study_area AS s
  ON ST_Intersects(ST_PointOnSurface(p.geom), s.geom)
ORDER BY p.bbl;

VACUUM ANALYZE spatial_units;

-- Checks - acres, lot count, duplicate BBLs and invalid shapes
SELECT ROUND((ST_Area(geom) / 43560)::numeric, 1) AS study_area_acres FROM study_area; -- 43,560 sq ft = 1 acre
SELECT COUNT(*) AS lots,
       COUNT(DISTINCT unit_id) AS unique_bbl,
       ROUND(SUM(area_sqft) / 43560, 1) AS lot_acres,
       COUNT(*) FILTER (WHERE NOT ST_IsValid(geom)) AS invalid_geoms
FROM spatial_units;
