import SwiftUI

/// Omen's own weather glyphs (drawn in design/glyphs, shipped in Shared/Glyphs.xcassets).
/// Raw values are the asset names.
public enum WeatherGlyph: String, CaseIterable, Sendable {
    case clear, clearNight = "clear-night", partlyCloudy = "partly-cloudy", partlyCloudyNight = "partly-cloudy-night"
    case cloudy, fog, haze, windy, drizzle, rain, heavyRain = "heavy-rain", sunShowers = "sun-showers"
    case thunderstorms, snow, flurries, sleet, hail

    /// The glyph for a WeatherKit SF Symbol name, or nil for rare conditions (tornado, hurricane…)
    /// that keep Apple's symbol.
    public init?(symbolName: String) {
        let parts = symbolName.split(separator: ".").filter { $0 != "fill" }.map(String.init)
        let rest = Set(parts.dropFirst())
        switch parts.first {
        case "cloud":
            if rest.contains("bolt") { self = .thunderstorms }
            else if rest.contains("heavyrain") { self = .heavyRain }
            else if rest.contains("drizzle") { self = .drizzle }
            else if rest.contains("sleet") { self = .sleet }
            else if rest.contains("hail") { self = .hail }
            else if rest.contains("snow") { self = .snow }
            else if rest.contains("fog") { self = .fog }
            else if rest.contains("rain") { self = rest.contains("sun") ? .sunShowers : .rain }
            else if rest.contains("sun") { self = .partlyCloudy }
            else if rest.contains("moon") { self = .partlyCloudyNight }
            else if rest.isEmpty { self = .cloudy }
            else { return nil }
        case "sun":
            self = rest.contains("haze") || rest.contains("dust") ? .haze : .clear
        case "moon":
            self = .clearNight
        case "wind":
            self = rest.contains("snow") ? .snow : .windy
        case "snowflake":
            self = .flurries
        case "smoke":
            self = .haze
        default:
            return nil
        }
    }
}

/// A square weather glyph: Omen's own art, or Apple's symbol in Omen's colors for rare conditions.
public struct WeatherGlyphView: View {
    let symbolName: String
    let tone: Tone

    public init(symbolName: String, tone: Tone) {
        self.symbolName = symbolName
        self.tone = tone
    }

    /// The empty margin around the glyph's visible ink, as fractions of its square.
    static func ink(symbolName: String) -> EdgeInsets {
        WeatherGlyph(symbolName: symbolName).flatMap { GlyphInk.insets[$0.rawValue] }
            ?? EdgeInsets(top: 0.125, leading: 0.125, bottom: 0.125, trailing: 0.125)
    }

    public var body: some View {
        if let glyph = WeatherGlyph(symbolName: symbolName) {
            Image(glyph.rawValue)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
        } else {
            let colors = GlyphPalette.colors(symbolName: symbolName, tone: tone).map(\.color)
            Image(systemName: symbolName)
                .resizable()
                .scaledToFit()
                .fontWeight(.light)
                .symbolRenderingMode(.palette)
                .foregroundStyle(colors[0], colors[1], colors[2])
                // Omen's art leaves about an eighth of the square empty on each side; match that.
                .scaleEffect(0.75)
        }
    }
}
