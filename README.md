# SDSS Final Project Evaluating Green Roof SDSS for Newtown Creek

A Spatial Decision Support System (SDSS) that ranks which roofs in Greenpoint and East Williamsburg, Brooklyn should get green roofs first to reduce stormwater runoff and sewer overflows or CSO into Newtown Creek estuary.

Monique, GTECH 361, Hunter College, Prof. Jochen Albrecht, Fall 2026


## How to run

You need PostgreSQL with PostGIS, Python 3, and npm from Node.js. 
The commands below are for a linux system.

1. Download the project:

```bash
git clone YOUR_REPO_URL
cd YOUR_REPO_NAME
```

2. Start PostgreSQL:

```bash
sudo systemctl start postgresql
```

3. Create the read only user that the API connects with. Replace `YOUR_PASSWORD` with the password the Flask app uses for `sdss_reader`:

```bash
psql -d postgres -c "CREATE ROLE sdss_reader LOGIN PASSWORD 'YOUR_PASSWORD';"
```

4. Create the database and restore the included copy:

```bash
createdb newtown_gr
pg_restore --no-owner -d newtown_gr db/newtown_gr.dump
```

5. Install the Python packages imported at the top of `api/app.py`.

6. Build and start the app:

```bash
cd web
npm install
npm run build
cd ../api
python3 app.py
```

7. Open http://127.0.0.1:5000/

### Optional: rebuild the tables and scores

The /db/newtown_gr.dump is included so you don't need to do this part but if you want to run the full scripts again from the data in raw_nyc run this folder:

```bash
./scripts/run_all.sh
```

## API via Flask

- GET /api/health -- checks the database connection
- GET /api/score -- scores with the default weights
- POST /api/v1/evaluate_scenario -- scores with custom weights all of them add up to 1.00


## How Green Roofs Are Evaluated

- Scores 1,319 roofs of 3,500 sq ft or more (DEP's green roof grant minimum) from 0 to 1
- Uses 4 criteria: environmental (runoff, 311 sewer complaints, distance to green infrastructure), freight, equity and cost
- Combines them with WLC (weighted sum, Lab 8) or Fuzzy AND (lowest score via Lab 7)
- Includes 4 stakeholder scenarios: Balanced, Runoff first, Industry first and Equity first
- Has a web map where you move the weight sliders and see the roofs re-ranked

## Stack

- Databases: PostgreSQL and PostGIS (database newtown_gr)
- GIS Processing: GDAL ogr2ogr for loading data
- Backend Proxy: Flask API (Python)
- Frontend Web app: React, Vite, Redux Toolkit, Tailwind, MapLibre GL JS dashboard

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

The original download files are not included in this repo. A copy of the database is included at db/newtown_gr.dump.

## Folders

- sql/ : SQL scripts 01 to 11, from the schema to the API function
- scripts/run_all.sh : rebuilds all tables and scoring logic from sql folder
- db/newtown_gr.dump : copy of the PostgreSQL database
- api/app.py : Flask API and web server
- web/ : dashboard source code
- logs/ : output of each run

---

## Resources
- Roof icon: Roof icons created by Magnific - Flaticon (https://www.flaticon.com/free-icons/roof)
- Basemap: graybeard style, adapted from my NYC Mesh Map v2 project
- Method: SDSS Engineering Guide and GTECH 361 Labs 7 to 12