WITH _scoped_src AS (
    SELECT * FROM "raw_live_earthquakes"
    WHERE "_synced_at" = (SELECT MAX("_synced_at") FROM "raw_live_earthquakes" WHERE "_synced_at" IS NOT NULL)
)
SELECT
    "mag",
    "place",
    DATETIME((CASE WHEN CAST("time" AS REAL) >= 100000000000000 THEN CAST("time" AS REAL) / 1000000.0 WHEN CAST("time" AS REAL) >= 100000000000 THEN CAST("time" AS REAL) / 1000.0 ELSE CAST("time" AS REAL) END), 'unixepoch') AS "time",
    DATETIME((CASE WHEN CAST("updated" AS REAL) >= 100000000000000 THEN CAST("updated" AS REAL) / 1000000.0 WHEN CAST("updated" AS REAL) >= 100000000000 THEN CAST("updated" AS REAL) / 1000.0 ELSE CAST("updated" AS REAL) END), 'unixepoch') AS "updated",
    "tz", "url", "detail", "felt", "cdi", "mmi", "alert", "status", "tsunami",
    "sig", "net", "code", "ids", "sources", "types", "nst", "dmin", "rms", "gap",
    "magType", "type", "title", "feature_id", "lon", "lat",
    KIRA_SPATIAL_MATCH("lat", "lon", 'world_countries', 100.0, 'Outside') AS "matched_region",
    "geometry_type",
    "_synced_at"
FROM _scoped_src
