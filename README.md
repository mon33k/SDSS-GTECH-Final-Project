# SDSS Final Project Evaluating Green Roof SDSS for Newtown Creek

A Spatial Decision Support System (SDSS) that ranks which roofs in Greenpoint and East Williamsburg, Brooklyn should get green roofs first to reduce stormwater runoff and sewer overflows or CSO into Newtown Creek estuary.

Monique, GTECH 361, Hunter College, Prof. Jochen Albrecht, Fall 2026


## How to run

1. Start PostgreSQL:

```bash
sudo systemctl start postgresql
```

2. Rebuild the database (once the raw data is loaded into raw_nyc):

```bash
cd ~/Documents/HUNTER_PROJECTS/GTECH361_GreenRoof_SDSS
./scripts/run_all.sh
```

3. Build the dashboard and start the app:

```bash
cd web
npm install
npm run build
cd ../api
python3 app.py
```

4. Open http://127.0.0.1:5000/

## API via Flask

- GET /api/health : checks the database connection
- GET /api/score : scores with the default weights
- POST /api/v1/evaluate_scenario : scores with custom weights all of them add up to 1.00


## How Green Roofs Are Evaluated 

- Scores 1,319 roofs of 3,500 sq ft or more (DEP's green roof grant minimum) from 0 to 1
- Uses 4 criteria: environmental (runoff, 311 sewer complaints, distance to green infrastructure), freight, equity and cost
- Combines them with WLC (weighted sum, Lab 8) or Fuzzy AND (lowest score via Lab 7)
- Includes 4 stakeholder scenarios: Balanced, Runoff first, Industry first and Equity first
- Has a web map where you move the weight sliders and see the roofs re-ranked

## Stack

- PostgreSQL and PostGIS(database newtown_gr)
- GDAL ogr2ogr for loading data
- Flask API (Python)
- React + Vite + Redux Toolkit + Tailwind + MapLibre GL JS dashboard

## Data

All public data via NYC Open Data and NYC Planning and data.ny.gov:

- NTA 2020 boundaries
- MapPLUTO 26v3
- Building footprints
- 311 sewer complaints (2021 to 2026)
- DEP green infrastructure
- NYS Disadvantaged Communities 2023
- Truck routes
- Industrial Business Zones

The raw data and the database are not included in this repo.

## Folders

- sql/ : SQL scripts 01 to 11, from the schema to the API function
- scripts/run_all.sh : rebuilds every table and score in about 30 seconds
- api/app.py : Flask API and web server
- web/ : dashboard source code
- logs/ : output of each run


## Resources

- Roof icon: Roof icons created by Magnific - Flaticon (https://www.flaticon.com/free-icons/roof)
- Basemap: graybeard style, adapted from my NYC Mesh Map v2 project
- Method: SDSS Engineering Guide and GTECH 361 Labs 7 to 12