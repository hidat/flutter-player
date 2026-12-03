# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

An early-stage Cupertino-style Flutter "Extended Archive" player for a radio station (currently KEXP), backed by the Splixer player API (currently staging). It loads a station and browses its library. Playback, instances and sessions are mostly empty stubs, and `just_audio` is declared but not yet used.

## Commands

```sh
flutter pub get
flutter run -d chrome
flutter build web
flutter analyze

flutter test                                                 # all tests
flutter test test/<file>_test.dart                           # one file
flutter test test/<file>_test.dart --plain-name "<name>"     # one test
```

- There is no `test/` directory yet, so `flutter test` fails until one is added.
- `flutter analyze` exits non-zero on the existing infos and warnings. Compare against the baseline instead of relying on the exit code.
- Most files are not `dart format` clean. `dart format lib` rewrites nearly all of them, so don't run it as a side effect of another change.
- Windows desktop builds need the Visual Studio C++ toolchain. `just_audio` as declared has no Windows or Linux implementation.

## Dart 3.13 syntax

The code uses primary constructors. This is valid, so don't rewrite it to classic constructors:

```dart
class Program(super.uid, super.status, {var String? shortCode}) extends BrandedEntity { ... }
class const ProgramListPage(final List<Program> items, {super.key}) extends StatelessWidget { ... }
class StationManager(ApiConfig apiConfig) extends ResourceEndpoint<Station> {
  this: super(apiConfig, Station.new, 'stations');   // initializer list
}
```

Only parameters marked `var` or `final` become fields. An unmarked parameter is visible to initializers only.

## Architecture

```
screens -> services -> resources (managers) -> resources/api -> HTTP
                  entities are shared by all layers
```

- **`resources/api/`** is the generic client. `ApiEndpoint` does HTTP GET and decodes an `ApiEnvelope`, the wrapper on every Splixer response (`status`, `version`, `data` as object or list, `counts`). `ResourceEndpoint<T>` adds the root path and resource name, and builds a `T` from a constructor tear-off plus `loadFromJson`. Only GET of a single resource (`getOne`) exists so far.
- **`resources/*_manager.dart`** holds one `ResourceEndpoint` subclass per API resource. `StationManager.defaultIncludes` is the `includes` query (`name[nested,nested]`) that decides which related collections the server returns, so new station data usually needs a change there as well as in `Station.loadFromJson`.
- **`services/`** holds app-wide singletons (private `_internal()` constructor and a factory returning `_instance`). `SplixerConfig` hardcodes the API host, root path and station ID. `StationService` makes the one station request and exposes its collections through non-null getters.
- **`screens/`** are grouped by domain. `LoadStationView` is the startup guard: it awaits `StationService().load()` before building the library, so screens below it read the service synchronously. Detail and list pages receive entities through their constructors and are pushed with `CupertinoPageRoute`. There is no router or state-management package, only `ChangeNotifier` and `ListenableBuilder`.

## Entity conventions

- The hierarchy is `ApiResource` -> `PlayerEntity` -> `BrandedEntity`. `BrandedEntity` is for anything with name, description, tag line and image, and lives in `banded_entity.dart` (filename is missing the "r").
- `uid` is the only identifier used for player resources. This is deliberate: the API has no auth, and uids resist enumeration.
- Each entity has a `fromJson` factory (requires `uid`), an overridden `loadFromJson` that mutates and returns `this`, and, if used in collections, a static `addListFromJson` that maps null to `[]`.
- `toJson` writes the same keys `loadFromJson` reads, so `fromJson(e.toJson())` round-trips. It writes every field including nulls, writes `DateTime`s as ISO 8601, writes single related entities as nested `toJson()` maps, and leaves out all `List` fields. `BrandedEntity` subclasses spread `...brandingToJson()`. When you add a field, update both methods.
- `ResourceEndpoint` bypasses `fromJson`, so all field parsing belongs in `loadFromJson`.
- JSON keys are snake_case. Embedded relations on entities are underscore-prefixed (`_program`, `_host`, `_show`), but the collections on `Station` are not.
- Some names differ from the API or UI: `Station.curatedMixes` is JSON `mix_categories` (parsed as `BrandedTag`), and the UI labels `Program`s as "Shows" although `Show` is a separate entity.
- For fields with defaults, copy the `field = json['x'] as int? ?? 100;` form from `Mix`, not the pattern in `Program` or `Host` (see below).

## Cupertino imports

The app uses `package:cupertino_ui/cupertino_ui.dart`, the decoupled successor to the SDK's `package:flutter/cupertino.dart`. They declare separate classes with the same names (themes and inherited widgets included), and a `cupertino_ui` widget doesn't see the SDK `CupertinoApp`'s theme. Don't import `package:flutter/cupertino.dart` or `package:flutter/material.dart` anywhere. Non-UI code (services, resources, engines) imports `package:flutter/foundation.dart` for things like `debugPrint`, not a UI library.

## Known pitfalls in existing code

Remove entries here as they are fixed.

- `Program.loadFromJson` and `Host.loadFromJson` declare locals that shadow the fields, so `priority`, `duration` and `Program.displayHost` always keep their defaults.
- `Instance.loadFromJson` never populates `profile`, and `ListenerProfile.loadFromJson` never populates `listenerId`. `Instance.toJson` writes the profile under `_profile`, a guessed key.
- `ListenerProfile.loadFromJson` casts `settings` as non-nullable, so it throws when `settings` is missing or null, including when it reads back a `toJson()` from a profile without settings.
- `ApiEnvelope.firstItem()` calls `items!.first()` and throws whenever `data` is a list.
- `ApiEnvelope.fromJson` throws when `version`, or `rows` within `counts`, is absent: in `as String ?? "1"` the cast runs before the fallback.
- `StationService.load()` leaves `_isLoading` set after a failure, so later calls return successfully without loading anything.
- `LoadStationView` catches only `HttpException`. Any other network or parse error leaves the spinner showing indefinitely.
