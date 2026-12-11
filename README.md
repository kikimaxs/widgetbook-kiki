# widgetbook-kiki

A [Widgetbook](https://www.widgetbook.io) catalog in Flutter web for keeping reusable screens and components as a
reference. It has no backend.

## Contents

- Micro-interactions: Liquid Copy (tap to copy a link with a liquid glass animation, drawn with a fragment shader)

## Run

```bash
cd apps/app
flutter run -d chrome
```

## Adding a component

1. Create it under `apps/app/lib/`.
2. Register it in `apps/app/lib/catalog.dart`.
3. In `apps/app`, run `flutter analyze` and `flutter test`.
