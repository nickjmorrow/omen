# Omen

<img src="Omen/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="96" align="right" alt="Omen app icon">

An iPhone weather app built around one medium home screen widget: right now, the week ahead and the next storm, at a glance, in custom-drawn glyphs on an indigo palette.

## What it does

- **One widget, three columns.** The current temperature and condition with today's low and high; the next five days with range bars; and a "Brewing" column that names the next rain, snow or storm (now and until when, at what hour, or on which day), or says "All quiet".
- **Range bars on a shared scale.** Every day's bar sits on one temperature scale across the week, so a cold day visibly sits to the left, and its ends are colored on a ramp from aqua (32°F and below) through gold (55°F) to orchid (78°F and above).
- **Custom weather glyphs.** 17 hand-drawn glyphs replace WeatherKit's SF Symbols; rare conditions (tornado, hurricane) fall back to Apple's symbol tinted in Omen's colors.
- **Stays correct when it's stale.** The widget slices a cached forecast to the moment it's shown, adds an entry at midnight so "today" rolls over, refetches when the cache is over 15 minutes old, and shows an "as of" line once data is more than an hour old.
- **A companion app** that previews the widget at its real size, adds a 12-hour strip, handles location permission and shows WeatherKit attribution.
- **Locale-aware temperatures.** Data is kept in °F and formatted in the device's unit.

## How it works

```
CoreLocation ─▶ Omen app ──┐                  ┌──▶ Omen app (preview, hourly strip)
                           ▼                  │
                   WeatherKit fetch ─▶ SharedStore (App Group UserDefaults)
                           ▲                  │
         OmenWidget ───────┘                  └──▶ OmenWidget (timeline: now + midnight)
```

- **OmenKit** (local Swift package) holds everything testable: the `Forecast` model and its time slicing, the WeatherKit fetch (`OmenWeather`), storm detection, the shared temperature scale and color ramp, glyph mapping, temperature formatting, the App Group store and the SwiftUI view for the medium widget.
- **Omen** (the app) gets one location fix ("while using" permission), saves it to the App Group, fetches the forecast and reloads the widget's timelines.
- **OmenWidget** reads the saved location and forecast, refetches when the cache is older than 15 minutes, and renders the same `MediumWidgetView` the app previews. Timelines refresh every 30 minutes.
- **Shared/** holds the glyph asset catalog, compiled into both the app and the widget.

## Tech stack

Swift 6, SwiftUI, WidgetKit, WeatherKit, CoreLocation, Swift Testing, XcodeGen. The design scripts use Node.js and headless Google Chrome.

## Getting started

### Requirements

- macOS with Xcode 26 (Swift 6.2 or later); the app targets iOS 26
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)
- An Apple Developer account, for WeatherKit and App Groups

### Configure

1. `cp .env.example .env` and set `DEVELOPMENT_TEAM` to your team ID (`scripts/generate-project.sh` reads it). In `project.yml`, change `bundleIdPrefix`, the bundle identifiers and the App Group identifier to your own. Update the App Group in `OmenKit/Sources/OmenKit/SharedStore.swift` to match.
2. At developer.apple.com, enable WeatherKit under App Services for the app's App ID (the Xcode capability alone isn't enough).

### Build and run

```bash
scripts/generate-project.sh
open Omen.xcodeproj
```

Run the `Omen` scheme on a device or simulator, allow location, then add the Omen widget (medium) to the home screen.

To work on the layout without WeatherKit, launch with `-sample` (or `-sampleShort` for a short forecast) under Edit Scheme → Run → Arguments, or from the command line:

```bash
xcodebuild -project Omen.xcodeproj -scheme Omen \
  -destination 'platform=iOS Simulator,name=<simulator>' build
```

### Regenerating art

- Glyphs: `node design/glyphs/build.mjs` draws `design/glyphs/glyphs.mjs` to SVG, renders 192 px PNGs into `Shared/Glyphs.xcassets` with headless Google Chrome, then runs `design/glyphs/ink.swift` to regenerate `GlyphInk.swift` (each glyph's visible-ink margins, so layouts align to what you see).
- App icon: `design/icon/build.mjs` needs an external icon generator module (`glass.mjs`, path set with `ICON_DESIGN_GLASS`) that isn't part of this repo; the rendered SVGs are committed.

## Tests

```bash
swift test --package-path OmenKit
```

33 tests (Swift Testing) across 8 files, runnable without Xcode or a device:

- `ForecastSlicingTests`, `StormTests`: slicing the forecast to a moment, staleness, and finding the next storm hourly or daily
- `RangeScaleTests`, `PaletteTests`, `GlyphPaletteTests`: the shared bar scale, the temperature color ramp and per-condition tones
- `WeatherGlyphTests`: mapping WeatherKit symbol names to glyphs, asset names, and ink measurements for every glyph
- `TemperatureTextTests`, `SharedStoreTests`: locale units and no "-0°", and App Group round trips (including corrupt data)

## Project layout

```
Omen/          SwiftUI app: location, refresh, widget preview, hourly strip
OmenWidget/    WidgetKit extension (medium widget)
OmenKit/       Swift package with the model, WeatherKit fetch, widget view and tests
Shared/        Glyphs.xcassets, shared by the app and the widget
design/
  glyphs/      Glyph source (glyphs.mjs), rendered SVGs and the build scripts
  icon/        App icon concepts and the build script
project.yml    XcodeGen spec; the .xcodeproj is generated, not committed
CLAUDE.md      Notes for AI coding agents working in this repo
```

## License

See [LICENSE](LICENSE).
