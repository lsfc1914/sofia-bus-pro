# Sofia Bus Pro — data sources

## Transit data integration plan

The app is intended to consume publicly available Sofia transit data, subject to
verification of current access terms, format, and update frequency.

- GTFS static: agency, routes, trips, stops, stop times, calendar.
- GTFS-Realtime (if officially provided): vehicle positions, trip updates,
  service alerts.
- Map tiles: use a provider whose license and attribution requirements are met.

## Implementation milestones

1. Validate official data source and licensing.
2. Download and parse GTFS into a local SQLite database.
3. Render stop and route layers on the map.
4. Integrate live updates if an authorized feed is available.
