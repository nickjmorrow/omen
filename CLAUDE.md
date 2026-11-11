# Omen

iPhone weather app whose point is one medium home screen widget (WeatherKit, CoreLocation, WidgetKit). Shared, testable code lives in the local Swift package `OmenKit`; the Xcode project is generated from `project.yml` with XcodeGen.

- Test: `swift test --package-path OmenKit`.
- Build: `xcodegen generate`, then `xcodebuild -project Omen.xcodeproj -scheme Omen -destination 'platform=iOS Simulator,name=<simulator>' build`. Launch with `-sample` (or `-sampleShort`) to use `Forecast.sample` instead of real weather.
- Glyph art: `node design/glyphs/build.mjs` (needs Google Chrome). App icon concepts: `node design/icon/build.mjs` (needs the icon-design skill's `glass.mjs`).
- Device ids and other machine-specific values live in the gitignored `CLAUDE.local.md`.
- This repo is public: tests, fixtures, sample data, docs and comments must be generic, with no personal data (real names, personal media or reading lists, calendars, health, money, machine names).
