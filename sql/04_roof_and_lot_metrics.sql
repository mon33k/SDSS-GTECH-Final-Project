-- Step 4 -Raw measures: roof area, runoff and MapPLUTO attributes
\set ON_ERROR_STOP on
SET search_path TO sdss, public;

-- One metrics row per lot
INSERT INTO unit_metrics (unit_id)
SELECT unit_id FROM spatial_units;

-- Roof area = building footprints whose inside point is in the lot
UPDATE unit_metrics AS m
SET raw_roof_area_sqft = r.roof_sqft
FROM (
  SELECT u.unit_id, SUM(ST_Area(b.geom)) AS roof_sqft
  FROM spatial_units AS u
  JOIN raw_nyc.buildings AS b
    ON ST_Intersects(u.geom, ST_PointOnSurface(b.geom))
  GROUP BY u.unit_id
) AS r
WHERE m.unit_id = r.unit_id;

--Lots with no building get 0
UPDATE unit_metrics SET raw_roof_area_sqft = 0 WHERE raw_roof_area_sqft IS NULL;

-- Roof runoff 1-inch storm equation is Q = C*I*A
-- C = 0.95, I = 1/12 ft of rain, A = roof sq ft, 7.48052 = gallons per cubic ft
UPDATE unit_metrics
SET raw_runoff_gal = ROUND((0.95 * (1.0 / 12) * raw_roof_area_sqft * 7.48052)::numeric, 2);

--MapPLUTO attributes joined on BBL
UPDATE unit_metrics AS m
SET raw_building_age       = CASE WHEN p.yearbuilt > 0 THEN 2026 - p.yearbuilt END, -- yrs since YearBuilt [0 = unknown]
    is_public              = COALESCE(p.ownertype IN ('C', 'M', 'O'), FALSE),   -- OwnerType C, M or O
    is_industrial          = COALESCE(p.landuse IN ('06', '07'), FALSE), -- LandUse 06 or 07
    raw_property_valuation = p.assesstot -- stored, not scored
FROM raw_nyc.mappluto AS p
WHERE p.bbl::bigint::text = m.unit_id;

-- Checks - all lots
SELECT COUNT(*)                                          AS metric_rows,
       COUNT(*) FILTER (WHERE raw_roof_area_sqft > 0)    AS lots_with_roof,
       COUNT(*) FILTER (WHERE raw_roof_area_sqft >= 1000) AS lots_roof_1000_plus,
       ROUND(SUM(raw_roof_area_sqft) / 43560, 1)         AS total_roof_acres,
       ROUND(SUM(raw_runoff_gal) / 1e6, 2)               AS total_runoff_million_gal,
       COUNT(*) FILTER (WHERE raw_building_age IS NULL)  AS age_unknown,
       COUNT(*) FILTER (WHERE is_public)                 AS public_lots,
       COUNT(*) FILTER (WHERE is_industrial)             AS industrial_lots
FROM unit_metrics;
