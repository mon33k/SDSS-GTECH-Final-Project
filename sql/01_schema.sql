-- SDSS Engineering Guide 2.1 DDL - adapted for green roof prioritization- Archetype B
\set ON_ERROR_STOP on
DROP SCHEMA IF EXISTS sdss CASCADE;
CREATE SCHEMA sdss;
SET search_path TO sdss, public;

-- Step 2 Primary Spatial Units = MapPLUTO tax lots
CREATE TABLE spatial_units (
  unit_id      VARCHAR(50) PRIMARY KEY, -- BBL
  unit_name    VARCHAR(100), -- address
  unit_type    VARCHAR(30) NOT NULL,  -- 'parcel'
  borough_code VARCHAR(2),   -- 'BK'
  area_sqft    NUMERIC(14, 2),   -- lot area in sq ft
  length_ft    NUMERIC(14, 2),  -- not used for parcels
  geom         GEOMETRY(Geometry, 2263) NOT NULL
);
CREATE INDEX idx_spatial_units_geom ON spatial_units USING GIST (geom);
CREATE INDEX idx_spatial_units_type ON spatial_units (unit_type);

-- Step 3- Hard Constraints and Feasibility Masking
CREATE TABLE feasibility_constraints (
  constraint_id        SERIAL PRIMARY KEY,
  unit_id              VARCHAR(50) REFERENCES spatial_units(unit_id) ON DELETE CASCADE,
  is_legally_eligible  BOOLEAN DEFAULT TRUE,  -- false: open space [LandUse 09]
  is_physically_viable BOOLEAN DEFAULT TRUE,  -- false: roof too small or no building
  clearance_violation  BOOLEAN DEFAULT FALSE, -- not used for roofs
  active_yard_conflict BOOLEAN DEFAULT FALSE,  -- not used for roofs (IBZ is a criterion instead)
  exclusion_reason     TEXT,
  CONSTRAINT uq_constraint_unit UNIQUE (unit_id)
);
CREATE INDEX idx_constraints_eligibility ON feasibility_constraints (is_legally_eligible, is_physically_viable);

-- Step 4 - Analytical Criteria Metrics
CREATE TABLE unit_metrics (
  metric_record_id SERIAL PRIMARY KEY,
  unit_id          VARCHAR(50) REFERENCES spatial_units(unit_id) ON DELETE CASCADE,

  -- Raw Environmental & Hydrological Measures 
  raw_flood_exposure       NUMERIC(10, 3),   -- 311 sewer complaints within 250 ft
  raw_permeability         NUMERIC(5, 2),  -- not used for roofs
  -- Raw Urban Infrastructure & Access Measures
  raw_curb_loss            NUMERIC(10, 2),   -- not used for roofs
  raw_transit_speed_impact NUMERIC(6, 2),    -- not used for roofs
  raw_network_distance     NUMERIC(10, 2), -- feet to nearest truck route
  -- Raw Socio-Demographic & Economic Measures
  raw_social_vulnerability NUMERIC(6, 3),     -- NYS DAC combined score
  raw_property_valuation   NUMERIC(14, 2), -- MapPLUTO assessed total value (stored, not scored)

  -- ADDED [green roof]- raw measures the Guide template has no column for
  raw_roof_area_sqft   NUMERIC(14, 2),   -- building footprint area on the lot
  raw_runoff_gal       NUMERIC(14, 2),    -- roof runoff 1-inch storm (Q = C*I*A)
  raw_gi_distance_ft   NUMERIC(10, 2),    -- ft to nearest DEP green infrastructure
  raw_building_age     NUMERIC(6, 1),      -- yrs since YearBuilt
  is_public            BOOLEAN,   -- OwnerType 'C', M or O
  in_ibz               BOOLEAN,   -- inside an Industrial Business Zone
  is_industrial        BOOLEAN,  -- LandUse 06 or 07
  -- ADDED [green roof]- standardized parts of the environmental score
  s_runoff  NUMERIC(4, 3) CHECK (s_runoff  BETWEEN 0 AND 1),
  s_sewer   NUMERIC(4, 3) CHECK (s_sewer   BETWEEN 0 AND 1),
  s_gi_gap  NUMERIC(4, 3) CHECK (s_gi_gap  BETWEEN 0 AND 1),

  -- Standardized Utility Scores from  0.000 = worst, 1.000 = best 
  score_environmental NUMERIC(4, 3) CHECK (score_environmental BETWEEN 0 AND 1),
  score_mobility      NUMERIC(4, 3) CHECK (score_mobility      BETWEEN 0 AND 1),
  score_social_equity NUMERIC(4, 3) CHECK (score_social_equity BETWEEN 0 AND 1),
  score_economic_cost NUMERIC(4, 3) CHECK (score_economic_cost BETWEEN 0 AND 1),

  last_computed TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_metrics_unit UNIQUE (unit_id)
);
CREATE INDEX idx_metrics_unit ON unit_metrics (unit_id);

-- Step 5 Stakeholder Profiles and Criterion Weights
CREATE TABLE stakeholder_profiles (
  profile_id           VARCHAR(30) PRIMARY KEY,
  profile_name         VARCHAR(100) NOT NULL,
  description          TEXT,
  weight_environmental NUMERIC(4, 3) NOT NULL,
  weight_mobility      NUMERIC(4, 3) NOT NULL,
  weight_social_equity NUMERIC(4, 3) NOT NULL,
  weight_economic_cost NUMERIC(4, 3) NOT NULL,
  CONSTRAINT chk_weights_sum CHECK (
    (weight_environmental + weight_mobility + weight_social_equity + weight_economic_cost) = 1.000
  )
);

-- My 4 scenarios via my stakeholder matrix 
INSERT INTO stakeholder_profiles
  (profile_id, profile_name, description,
   weight_environmental, weight_mobility, weight_social_equity, weight_economic_cost)
VALUES
  ('runoff_first',   'Runoff First',   'NYC DEP and residents: maximum roof runoff capture and sewer relief', 0.550, 0.150, 0.150, 0.150),
  ('industry_first', 'Industry First', 'Industrial, warehousing and DOT: avoid construction conflict with freight and active industry', 0.150, 0.500, 0.100, 0.250),
  ('equity_first',   'Equity First',   'Environmental justice groups and residents: invest in disadvantaged communities', 0.250, 0.100, 0.500, 0.150),
  ('balanced',       'Balanced',       'Equal-weighted inter-agency baseline scenario', 0.250, 0.250, 0.250, 0.250);

-- Step 6 - Parameterized Multi-Criteria Scoring View [WLC]
CREATE OR REPLACE VIEW v_candidate_evaluations AS
SELECT
  u.unit_id,
  u.unit_name,
  u.unit_type,
  p.profile_id,
  p.profile_name,
  c.is_legally_eligible,
  c.is_physically_viable,
  (c.is_legally_eligible AND c.is_physically_viable AND NOT c.clearance_violation
   AND NOT c.active_yard_conflict) AS is_feasible,
  ROUND((
      (m.score_environmental * p.weight_environmental) +
      (m.score_mobility      * p.weight_mobility) +
      (m.score_social_equity * p.weight_social_equity) +
      (m.score_economic_cost * p.weight_economic_cost)
  ), 4) AS composite_suitability_score,
  u.geom
FROM spatial_units u
JOIN feasibility_constraints c ON u.unit_id = c.unit_id
JOIN unit_metrics m ON u.unit_id = m.unit_id
CROSS JOIN stakeholder_profiles p;
