--Check the raw layers in raw_nyc before building anything
-- Update table statistics after loading w/ ogr2ogr
VACUUM ANALYZE raw_nyc.nta2020;
VACUUM ANALYZE raw_nyc.buildings;
VACUUM ANALYZE raw_nyc.sewer_311;
VACUUM ANALYZE raw_nyc.dep_gi;
VACUUM ANALYZE raw_nyc.truck_routes;
VACUUM ANALYZE raw_nyc.dac_2023;
VACUUM ANALYZE raw_nyc.ibz;
VACUUM ANALYZE raw_nyc.mappluto;

--Check geometry type and SRID should be 2263 = ft;
SELECT f_table_schema, f_table_name, f_geometry_column, coord_dimension, srid, type
FROM public.geometry_columns
WHERE f_table_schema = 'raw_nyc'
ORDER BY f_table_name;

-- Row count for each of the 8 layers
SELECT 'nta2020' AS layer, COUNT(*) AS rows FROM raw_nyc.nta2020
UNION ALL SELECT 'buildings',    COUNT(*) FROM raw_nyc.buildings
UNION ALL SELECT 'sewer_311',    COUNT(*) FROM raw_nyc.sewer_311
UNION ALL SELECT 'dep_gi',       COUNT(*) FROM raw_nyc.dep_gi
UNION ALL SELECT 'truck_routes', COUNT(*) FROM raw_nyc.truck_routes
UNION ALL SELECT 'dac_2023',     COUNT(*) FROM raw_nyc.dac_2023
UNION ALL SELECT 'ibz',          COUNT(*) FROM raw_nyc.ibz
UNION ALL SELECT 'mappluto',     COUNT(*) FROM raw_nyc.mappluto;
