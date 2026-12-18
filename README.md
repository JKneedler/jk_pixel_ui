# jk_pixel_ui

A shared pixel-art Flutter UI kit — code-drawn buttons, cards, fields, bars
and sheets, plus a theme engine — extracted from
[Questvale](https://github.com/JKneedler/questvale) so the same components
can be reused (and updated in one place) across multiple apps.

Nothing here is a texture: every box is painted on a pixel grid from a
theme's colours, so a new theme is only a set of colours.

## What's in here

- **Style** (`lib/src/style/`) — `QvPixelBox` and its painter, which draw a
  stepped-corner box as `raised` (buttons, cards), `inset` (fields, wells) or
  `frame` (a ring, e.g. a rarity border). `QvPixelStyle.standard` holds the
  shared proportions; `QvPixelColors` is a main/light/dark set. Also the
  pixel glyphs and tick.
- **Widgets** (`lib/src/widgets/`) — buttons, cards, backgrounds, resource
  bars, bottom sheets, form controls and small animation wrappers. Exported
  from the single barrel file `lib/jk_pixel_ui.dart`.
- **Theme engine** (`lib/src/theme/`) — `ThemeCubit`/`ThemeState`, driven by
  an app-supplied `ThemePersistence` implementation (the library has no
  opinion on *where* the chosen theme is stored — that's the consuming app's
  job).
- **Themes** (`lib/src/constants.dart`) — the three shipped palettes
  (`charcoal-gold`, `sunrise-peach`, `violet-dusk`). Add one by adding an
  `AppTheme` to `APP_THEMES`.
- **Text sizes** — `QvType`: display 30, title 24, body 18, small 14.

## Using it from another app

Not yet published to pub.dev — consume it as a path or git dependency:

```yaml
dependencies:
  jk_pixel_ui:
    path: ../jk_pixel_ui   # local development
    # or:
    # git:
    #   url: https://github.com/JKneedler/jk_pixel_ui.git
```

Then:

```dart
import 'package:jk_pixel_ui/jk_pixel_ui.dart';
```

The app supplies the font (set `fontFamily` on its `ThemeData`) and should
build its `ThemeData` from the active theme's `colorScheme`.

## Design conventions

- Raised elements are outlined in a darker tint of their own colour, with a
  light top row and a darker lip that collapses when pressed. Recessed fields
  have no outline.
- Hierarchy in text comes from size and colour, not weight.
