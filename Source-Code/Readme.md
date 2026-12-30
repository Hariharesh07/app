# ShelfLoop

ShelfLoop is a Flutter app targeting **Android** and **web**. It starts with a responsive
Material 3 experience, an animated branded splash, onboarding for uniform reuse, textbook
exchange, and free donations, plus a small, replaceable sample data source.

## Run locally

From this directory:

```shell
flutter pub get
flutter run -d chrome
```

For Android, start an emulator or connect a device and run `flutter run`.

## Architecture

`lib/` is organized by feature:

- `app/` — app composition and theme.
- `core/` — shared design-system values.
- `features/shelf/domain/` — book entity, repository contract, and use case.
- `features/shelf/data/` — sample data source and repository implementation.
- `features/shelf/presentation/` — responsive screens and reusable widgets.

The sample source can be replaced by an API or local database by implementing
`ShelfRepository`; presentation code depends on the domain contract, not the data source.

## Permissions

The sample app stores no sensitive data and uses no device services, so it requests no
Android runtime permissions. Add only the specific platform permission needed when a feature
such as remote networking or camera-based book scanning is introduced.

## Checks

```shell
flutter analyze
flutter test
```
