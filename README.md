# widgetbook-kiki

A [Widgetbook](https://www.widgetbook.io) catalog in Flutter web. It keeps screens and components from earlier work so
they can be reused and studied.

It is a reference only. There is no backend, and sample data resets when the page reloads. Screen text inside the app is
in Indonesian.

## Run

```bash
cd apps/app
flutter run -d chrome
```

## Contents

| Category | What is in it |
|---|---|
| `Fondasi` (foundations) | Colors, money text styles, sizes |
| `Komponen` (components) | Buttons, inputs, banners, screen states, dialogs, receipt |
| `Layar` (screens) | Login, sales, cart, payment, sale saved, products, report |
| `Alur terhubung` (connected flow) | Login to receipt, with stock and report updating |

`apps/app/lib/kasir_umkm/` is copied from a point-of-sale app: theme, components, text, money calculation and receipt.
Change the source and copy it again instead of editing it here.

The screens in `apps/app/lib/templates/` are rebuilt without a server, camera, printer or device storage, so they are
simpler than the originals. They have no discount, tax, photos, offline mode, held orders, returns or cash closing.

## Adding a screen

1. Create `apps/app/lib/templates/<name>_template.dart` using `Tok` and the existing components.
2. Register it in `apps/app/lib/catalog.dart`.
3. In `apps/app`, run `flutter analyze` and `flutter test`.
