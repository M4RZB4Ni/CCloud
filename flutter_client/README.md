# CCloud Flutter client

This standalone Flutter app currently displays a CCloud placeholder. Web is
the only configured target. The native Kotlin Android app builds separately
from the repository root.

## Run locally

Use Flutter stable with Dart 3.11 or later in the 3.x series and Chrome.
From the repository root, run

```sh
cd flutter_client
flutter pub get
flutter run -d chrome
```

## Verify

Run these commands from `flutter_client/`.

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web
```

To preview the compiled site with Python 3, run
`python -m http.server 8080 --bind 127.0.0.1 --directory build/web`
and open [localhost](http://127.0.0.1:8080/).

Keep secrets out of the client. Browser users can inspect bundled code and assets.

## Architecture

Each feature owns three layers. Domain contains pure Dart models, contracts
and use cases when needed. Data implements the contracts using sources, DTOs
and mappers. Presentation owns pages, widgets and `cubits/`, with separate
files for Cubits and state. Data and presentation depend on domain and stay
independent of each other. Features do not import other features.

Shared models and enums live in `core/domain/models/` and `core/domain/enums/`.
`Result<T>` represents success or a sanitized failure. `core/services/` holds
download and local preference contracts. A download request indicates a
platform handoff only. Playback remains feature-specific. Future browser
implementations belong in `core/services/web/` or feature `data/adapters/web/`.
Keep platform types behind these boundaries and follow the [security policy](../SECURITY.md).

Only [app/di](lib/app/di/) uses `get_it`. Each app owns an isolated container.
[Routing](lib/app/routing/) maps paths to pages. Shared widgets, responsive
spacing and system-selected light and dark themes live in `core/presentation/`.
Run `flutter test test/architecture` to check dependency directions.

### Example catalog flow

Without a source, the home page shows the CCloud mark. The [widget tests](test/widget_test.dart)
inject a synthetic source into `AppDependencies`. The catalog module registers
a lazy repository and a factory for each route's Cubit. The home page creates
and closes the Cubit through `BlocProvider`. On load, the repository maps
validated DTOs to `MediaSummary` values. The Cubit suppresses duplicate loads,
ignores late results after disposal and drives loading, success, empty or
failure UI with retry. The fixture schema is independent of any live API.

## License

Copyright (c) 2025 Hossein Pira. The [MIT license](../LICENSE) is included
in the web build as [LICENSE.txt](web/LICENSE.txt).
