# CCloud Flutter client

This standalone Flutter app currently displays a CCloud placeholder. Web is
the only configured target. The native Kotlin Android app builds separately
from the repository root.

Read the [architecture guide](docs/architecture.md) for the feature layout,
dependency rules and an end-to-end catalog example using test fixtures.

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

## License

Copyright (c) 2025 Hossein Pira. The [MIT license](../LICENSE) is included
in the web build as [LICENSE.txt](web/LICENSE.txt).
