# Live Global Earthquake Watch (`Live_Earthquake_Watch`)

An end-to-end **real-time global seismic monitoring pipeline, ML clustering engine, geospatial command dashboard, and automated alerting system** built with **Kira Workstation**.

Powered by live data from the **US Geological Survey (USGS) Global Seismic Feed**, this project continuously ingests real earthquakes worldwide, enriches coordinates with country boundaries offline, groups seismic activity into risk tiers using K-Means ML, visualizes hotspots on synchronized Choropleth + GPS maps, and fires automated alerts for major M4.5+ events — even when the app is closed.

---

## Architecture (Medallion + Live ML Pipeline)

```text
USGS Live GeoJSON API (earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_day.geojson)
   │
   ▼  [Bronze — Raw Append Ingestion]
raw_live_earthquakes
   │  • Live API connector (append mode with `_synced_at` batch tracking)
   │  • 100% immutable raw source
   ▼  [Silver — Live Dynamic View]
latest_raw_live_earthquakes
   │  • Auto-detected Unix millisecond epoch timestamps (`time`, `updated`) → readable UTC timestamps
   │  • Offline Spatial Join (`World — 176 Countries` + Nearest-Border fallback within 100 km) → `matched_region`
   │  • Scoped to latest sync batch and auto-updates on every API sync
   ▼  [Gold — ML Auto-Sync Mart]
gold_live_earthquake_cluster
   │  • Unsupervised K-Means Clustering (`K=4`) on `mag`, `lat`, `lon`, `sig`, `gap`
   │  • Automatically separates High-Impact global quakes, Remote/Offshore events, and Regional micro-tremors
   │  • Saved as reusable ML recipe (`plans/ml/gold_live_earthquake_cluster.json`) — auto-refreshes on sync
   ▼  [Dashboards & Automated Alerting]
Global Earthquake Command Dashboard + Major Global Earthquake Alert (`mag >= 4.5`)
```

---

## Key Features Implemented

### 1. Live Public API Ingestion & Unix Timestamp Normalization
- Ingests live global earthquake GeoJSON directly from **USGS** (`all_day.geojson`) in `append` mode.
- Converts 13-digit Unix millisecond timestamps (`time`, `updated`) into clean SQL timestamps while preserving the untouched Bronze source.

### 2. Offline Global Spatial Join (GPS → Country)
- Enriches raw `(lat, lon)` epicenters using Kira's built-in **`World — 176 Countries`** boundary pack with **Nearest-Region Fallback (100 km)** for coastal/strait earthquakes, while keeping mid-ocean events cleanly labeled as `Outside`.

### 3. Unsupervised Machine Learning (K-Means Clustering)
- Runs **K-Means Clustering (`K=4`)** across magnitude (`mag`), coordinates (`lat`, `lon`), USGS significance (`sig`), and station azimuthal gap (`gap`).
- Discovers 4 natural seismic tiers without manual labels — isolating the high-severity global tail (`Avg mag ~4.5–5.0`) from everyday background tremors.
- Auto-refreshes via `plans/ml/gold_live_earthquake_cluster.json` whenever fresh USGS data is synced.

### 4. Executive Command Dashboard (`Global earthquake Command`)
6 synchronized live widgets powered by `gold_live_earthquake_cluster`:
- **KPI — Active Quakes (24h):** Total live seismic events in the latest window
- **KPI — Peak Magnitude:** Highest recorded global magnitude
- **World Choropleth Map (`Peak Magnitude by Country`):** Country-level peak intensity with Risk color ramp + Alert Focus overlay
- **Live GPS Pin Map (`Mag by Cluster Label`):** Interactive global markers colored by ML cluster with full `place` tooltips, smooth click-to-zoom, and 3-state **`Alerts / Alerts Only / Off`** spotlight toggle
- **Horizontal Bar (`Quakes By Country`):** Event volume breakdown across countries and offshore zones
- **Bar Chart (`Average Mag by Cluster Label`):** Visual comparison of average magnitude across the 4 K-Means clusters

### 5. 24/7 Autonomous Monitoring & Deduplicated Alerting
- **Alert Rule (`Major Global Earthquake Alert`):**
  - Triggers when `mag >= 4.5` (`CRITICAL`) on `gold_live_earthquake_cluster`
  - Uses **`Once per new match`** row fingerprinting (`last_match_hashes`) so each major earthquake alerts once without hourly spam
  - Human-readable dynamic message template:
    `Major M{{mag}} Earthquake detected near {{place}} ({{matched_region}})! {{breach_count}} strong event(s) >= 4.5 in the last 24h.`
  - One-click **`Map →`** jump from Notification Logs directly to the alerting locations on the dashboard map
- **Background Automation:** Configured with both Kira's in-app **Pipeline Scheduler** and headless **`kira_daemon` Off-Project Background Sync** (continues syncing, refreshing ML, and firing alerts even when Kira is closed or after reboot).

---

## Project Structure

```text
Live_Earthquake_Watch/
├── config/
│   ├── config.yaml            # Pipeline, database, API source & scheduler config
│   ├── dashboards.yaml        # Global Earthquake Command dashboard layout
│   └── alerts.yaml            # Major Global Earthquake Alert rule & match hashes
├── data/
│   └── etl_db/etl.db          # Local SQLite Medallion database (Bronze / Silver / Gold)
├── plans/
│   └── ml/
│       └── gold_live_earthquake_cluster.json   # Auto-refresh K-Means ML recipe
├── sql/
│   ├── silver/                # Silver Live Dynamic View SQL
│   └── gold/                  # Gold Mart SQL
└── README.md
```

---

## Tech Stack
- **Platform:** Kira Workstation (Local-First ETL, Offline GIS, ML Studio, Live Dashboards & Alerting)
- **Data Source:** USGS Earthquake Hazards Program Live GeoJSON API
- **Database:** SQLite (Medallion Architecture + Live Dynamic Views)
- **ML Engine:** `scikit-learn` (K-Means Clustering with Standardization)

## Dashboard Preview

![Dashboard Preview](assets/dashboard.png)
