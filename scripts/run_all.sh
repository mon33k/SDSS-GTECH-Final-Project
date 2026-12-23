#!/bin/bash
# Rebuild the Green Roof SDSS from the raw tables in raw_nyc.
# Usage (from the project folder):./scripts/run_all.sh
set -e                       

DB="newtown_gr"
LOG="logs/run_all_$(date +%F_%H%M).log"
cd ~/Documents/HUNTER_PROJECTS/GTECH361_GreenRoof_SDSS

echo "=== Rebuild started $(date) ===" | tee "$LOG"

echo "--- 01 schema (Guide 2.1 tables)"          | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/01_schema.sql            2>&1 | tee -a "$LOG"
echo "--- 02 spatial units (tax lots)"           | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/02_spatial_units.sql     2>&1 | tee -a "$LOG"
echo "--- 03 topology check"                     | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/03_topology_check.sql    2>&1 | tee -a "$LOG"
echo "--- 04 roof area and lot attributes"       | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/04_roof_and_lot_metrics.sql 2>&1 | tee -a "$LOG"
echo "--- 05 feasibility mask"                   | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/05_feasibility.sql       2>&1 | tee -a "$LOG"
echo "--- 06 distances"                          | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/06_distances.sql         2>&1 | tee -a "$LOG"
echo "--- 07 overlays (IBZ, DAC)"                | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/07_overlays.sql          2>&1 | tee -a "$LOG"
echo "--- 08 spread check"                       | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/08_spread_check.sql      2>&1 | tee -a "$LOG"
echo "--- 09 scores (Guide 4.1 / 4.2)"           | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/09_scores.sql            2>&1 | tee -a "$LOG"
echo "--- 10 scenario results"                   | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/10_results.sql           2>&1 | tee -a "$LOG"
echo "--- 11 API function + grants"              | tee -a "$LOG"
psql -d "$DB" -v ON_ERROR_STOP=1 -f sql/11_api.sql               2>&1 | tee -a "$LOG"

echo "=== Rebuild finished $(date) ===" | tee -a "$LOG"
