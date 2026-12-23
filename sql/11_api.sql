-- API scoring function and read only access for Flask
\set ON_ERROR_STOP on

-- Takes 4 weights and a method - returns every feasible lot with its score and rank
CREATE OR REPLACE FUNCTION sdss_api.fn_score_newtown(
  w_env numeric, w_mob numeric, w_soc numeric, w_cost numeric, method text DEFAULT 'wlc')
RETURNS TABLE (lot_id text, lot_name text, score numeric, rk bigint, geojson text)
LANGUAGE plpgsql STABLE AS $$
BEGIN
  -- Check inputs first [Lab 12 Step 0.3]
  IF ROUND(w_env + w_mob + w_soc + w_cost, 3) <> 1.000 THEN
    RAISE EXCEPTION 'Weights must sum to 1.000 (got %)', w_env + w_mob + w_soc + w_cost;
  END IF;
  IF method NOT IN ('wlc', 'fuzzy_and') THEN
    RAISE EXCEPTION 'method must be wlc or fuzzy_and (got %)', method;
  END IF;

  RETURN QUERY
  WITH s AS (
    SELECT u.unit_id, u.unit_name, u.geom,
           CASE WHEN method = 'wlc' THEN -- WLC = weighted sum [Guide 4.3, Lab 8]
                  m.score_environmental * w_env + m.score_mobility      * w_mob
                + m.score_social_equity * w_soc + m.score_economic_cost * w_cost
                ELSE -- Fuzzy AND = lowest score [Lab 7]
                  LEAST(m.score_environmental, m.score_mobility,
                        m.score_social_equity, m.score_economic_cost)
           END AS sc
    FROM sdss.spatial_units           AS u
    JOIN sdss.unit_metrics            AS m ON m.unit_id = u.unit_id
    JOIN sdss.feasibility_constraints AS c ON c.unit_id = u.unit_id
    -- Feasible lots only
    WHERE c.is_legally_eligible AND c.is_physically_viable
      AND NOT c.clearance_violation AND NOT c.active_yard_conflict
  )
  SELECT s.unit_id::text, s.unit_name::text, ROUND(s.sc, 4),
         RANK() OVER (ORDER BY s.sc DESC),
         ST_AsGeoJSON(ST_Transform(s.geom, 4326), 6) -- lat/long for the web map
  FROM s;
END;
$$;

--Read login for Flask: connect, read and run the function
GRANT CONNECT ON DATABASE newtown_gr TO sdss_reader;
GRANT USAGE ON SCHEMA sdss_api, sdss TO sdss_reader;
GRANT SELECT ON sdss.spatial_units, sdss.unit_metrics, sdss.feasibility_constraints,
                sdss.stakeholder_profiles, sdss.v_candidate_evaluations TO sdss_reader;
GRANT EXECUTE ON FUNCTION sdss_api.fn_score_newtown(numeric, numeric, numeric, numeric, text) TO sdss_reader;

-- TEST 1: Balanced WLC = match 10_results.sql (#1 = 60 KINGSLAND AVENUE, 0.7775)
SELECT lot_id, lot_name, score, rk
FROM sdss_api.fn_score_newtown(0.25, 0.25, 0.25, 0.25, 'wlc')
ORDER BY rk LIMIT 5;

-- TEST 2: Fuzzy AND = match 10_results.sql (#1 = 202 GRAHAM AVENUE, 0.708)
SELECT lot_id, lot_name, score, rk
FROM sdss_api.fn_score_newtown(0.25, 0.25, 0.25, 0.25, 'fuzzy_and')
ORDER BY rk LIMIT 5;
