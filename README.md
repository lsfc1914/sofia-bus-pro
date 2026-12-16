# Sofia Bus Pro 🚌

Sofia public transport companion app. The repository contains the existing Flutter
prototype and a separate native Android MVP built with Kotlin and Jetpack Compose.

## Planned features
- Sofia transport map with stops and vehicles
- Live arrivals and timetables
- Route planning from A to B
- Favorite stops and lines
- Bulgarian-first interface

## Development
This repository contains the Flutter app source. Live transport data and route planning will be integrated in later milestones.

## Getting started
1. Install Flutter SDK and Android tooling.
2. Run `flutter pub get`.
3. Run `flutter run`.

## Native Android MVP

Open `native-android/` in Android Studio and run the `app` configuration. It includes
a dark OpenStreetMap-based map, simulated moving Sofia vehicles, vehicle details,
and line filters. The map uses public CARTO tiles based on OpenStreetMap data and
requires an internet connection. Vehicle positions are mock data, not a live feed.

Recent additions (0.2.0):

- Settings screen with DataStore persistence: BG/EN language toggle, map style
  (dark / light / contrast), dark mode, initial zoom, map start position, keep
  screen on, service stops, haptic feedback, and hideable floating map buttons.
- Timetable screen opened from vehicle details: holiday toggle, stop dropdown,
  and an hourly departure table generated from the demo line data.
- Floating map actions: premium (crown), share, compass/my location, attractions,
  saved places pin, and favorites.

