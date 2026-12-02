# Quake Watch

A live earthquake feed for Android and iOS, built as a reference for how I
structure a Flutter app: feature-first Clean Architecture, Riverpod with sealed
states, typed failures instead of exceptions, and a test suite that covers the
error paths rather than only the happy one.

Data comes from the [USGS earthquake feed](https://earthquake.usgs.gov/earthquakes/feed/v1.0/geojson.php)
— public, no API key, nothing to configure.

<p align="center">
  <img src="docs/screenshots/feed.jpg" width="320" alt="Feed screen showing recent earthquakes"/>
</p>

## Features

- **Live feed** of recent events, newest first, with magnitude-banded colour coding.
- **Filters** by time window (hour / day / week / month) and magnitude band (all / 1.0+ / 2.5+ / 4.5+ / significant).
- **Search** by place name, applied locally so typing never refetches.
- **Detail view** — magnitude, depth, local time, coordinates, significance, felt reports, tsunami warning, and a link to the USGS event page.
- **Offline fallback** — the last successful response per filter is cached; a failed fetch shows that list behind a banner instead of an error page.
- **English and Arabic**, including RTL layout.
- **Light and dark** themes from a single seed colour.

## Architecture

```
lib/
  core/
    design_system/   colours, spacing, radius, severity palette
    error/           Failure (sealed), Result<T> (sealed)
    network/         Dio client, DioException -> Failure mapping
    navigation/      route constants, GoRouter setup
    widgets/         shared loader / message views
  features/quakes/
    domain/          entities + repository interface — no Flutter, no Dio
    data/            DTOs, data sources (real + fake), repository impl
    presentation/    sealed state, notifier, providers, screens, widgets
```

The dependency arrow only ever points inward. `domain` imports nothing from
`data` or `presentation`; `presentation` depends on the repository *interface*,
never on Dio or SharedPreferences.

## Decisions worth explaining

**Repositories return `Result<T>`, they never throw.** A sealed `Result` plus a
sealed `Failure` means the analyser rejects a switch that forgets the failure
path. With exceptions, a missed `catch` is a runtime crash a user finds; here it
is a compile error I find.

**One `Failure` set for the whole app.** `network`, `server`, `parsing`,
`unexpected`. Mapping `DioException` to these lives in one file, so every
feature agrees on what a timeout is instead of each repository inventing its
own idea.

**The notifier watches only part of the query.** Band and window decide which
feed file to fetch; search does not. `ref.watch(quakeQueryProvider.select(...))`
narrows the dependency so typing filters the list already in memory. Watching
the whole query would fire a network request per keystroke and clear the list
the user is typing against — I wrote it that way first, and the test
`typing filters the list without refetching` is what caught it.

**A failed fetch prefers stale data over an error screen.** If the cache has
something usable, the user gets it with a "showing cached results" banner. An
empty cache is treated as no cache — showing an empty list behind an offline
banner is worse than an honest error with a retry button.

**Entities are not DTOs.** The GeoJSON shape (`[lon, lat, depth]` in one array,
nullable `mag` and `place`) stays in the data layer. The UI gets a `Quake` with
non-null fields and a `severity` getter, so a change at USGS stops at the
mapping function.

**A `FakeQuakeDataSource` ships in `lib/`, not just `test/`.** Overriding one
provider with it runs the whole app with no network — the same override the
widget tests use. A fake that only exists in tests drifts from the real one.

## Tests

43 tests: `flutter test`

| Area | What is covered |
|---|---|
| Entity | severity banding at every boundary, shallow-depth rule |
| Query | feed path for every band/window pair |
| DTO | GeoJSON decoding, coordinate order, null mag/place, blank place |
| Failure mapping | each `DioExceptionType`, flat and nested server messages, status-code fallback |
| Repository | sort order, per-query cache keys, corrupt cache recovery, parse errors |
| Notifier | loading, success, cache fallback, empty-cache-is-not-a-fallback, search filtering |
| Widget | rows render, tsunami marker, search filters, empty view, retryable error, cached banner, Arabic RTL |

## Run it

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Requires Flutter 3.44+ / Dart 3.12+. No keys, no `.env`, no backend to start.

To run against the bundled sample data instead of the network, override one
provider in `main.dart`:

```dart
overrides: [
  sharedPreferencesProvider.overrideWithValue(prefs),
  quakeDataSourceProvider.overrideWithValue(FakeQuakeDataSource()),
]
```

## CI

GitHub Actions runs `flutter analyze` and `flutter test` on every push and pull
request, and builds a release APK on `main`. See
[.github/workflows/ci.yml](.github/workflows/ci.yml).

## What I would add next

- A map view of the visible events (deliberately left out here — adding Google
  Maps would mean an API key, and this repo is meant to clone and run).
- Pagination for the month feed, which can exceed 10,000 events.
- Push notifications for events above a user-chosen magnitude near a saved location.
- Golden tests for the tile at each severity band.

## Licence

MIT — see [LICENSE](LICENSE).
