# Omen

iPhone weather app whose point is one medium home screen widget (WeatherKit, CoreLocation, WidgetKit). Shared, testable code lives in the local Swift package `OmenKit`; the Xcode project is generated from `project.yml` with XcodeGen.

- Test: `swift test --package-path OmenKit`.
- Build: `scripts/generate-project.sh` (runs XcodeGen; the team id comes from the gitignored `.env`, see `.env.example`), then `xcodebuild -project Omen.xcodeproj -scheme Omen -destination 'platform=iOS Simulator,name=<simulator>' build`. Launch with `-sample` (or `-sampleShort`) to use `Forecast.sample` instead of real weather.
- Before calling a change done, run `scripts/check` (format, lint, SharedUI lint, OmenKit tests, unsigned simulator build of app and widget; CI runs the same script). `scripts/check --fast` is format and the lints only; `swiftformat .` fixes formatting. Rules: `.swiftformat`, `.swiftlint.yml` (tests may force-cast: `OmenKit/Tests/.swiftlint.yml`).
- UI: read SharedUI's `AGENTS.md` (`~/Projects/shared-ui/AGENTS.md`, or the `shared-ui` checkout under `OmenKit/.build`) before writing any SwiftUI. Colors, type, spacing and radii come from its tokens and the `.omen` theme; `scripts/check` runs its lint rules (`lint/shared-ui`, never edited by hand; re-run shared-ui's `lint/sync` after moving to a newer version) over `Omen`, `OmenKit/Sources` and `OmenWidget`. The plate widget is one fixed drawing: its type is `Font.drawing` and its corners `Radius.widget` / `Radius.widgetInset`; `lint/suppressions.allow` is empty.
- Glyph art: `node design/glyphs/build.mjs` (needs Google Chrome). App icon concepts: `node design/icon/build.mjs` (needs the icon-design skill's `glass.mjs`).
- Device ids and other machine-specific values live in the gitignored `CLAUDE.local.md`.
- This repo is public: tests, fixtures, sample data, docs and comments must be generic, with no personal data (real names, personal media or reading lists, calendars, health, money, machine names).
