import Testing
@testable import OmenKit

@Test func glyphForCommonSymbols() {
    #expect(WeatherGlyph(symbolName: "sun.max") == .clear)
    #expect(WeatherGlyph(symbolName: "moon.stars") == .clearNight)
    #expect(WeatherGlyph(symbolName: "cloud.sun") == .partlyCloudy)
    #expect(WeatherGlyph(symbolName: "cloud.moon") == .partlyCloudyNight)
    #expect(WeatherGlyph(symbolName: "cloud") == .cloudy)
    #expect(WeatherGlyph(symbolName: "cloud.fog") == .fog)
    #expect(WeatherGlyph(symbolName: "sun.haze") == .haze)
    #expect(WeatherGlyph(symbolName: "wind") == .windy)
    #expect(WeatherGlyph(symbolName: "cloud.drizzle") == .drizzle)
    #expect(WeatherGlyph(symbolName: "cloud.rain") == .rain)
    #expect(WeatherGlyph(symbolName: "cloud.heavyrain") == .heavyRain)
    #expect(WeatherGlyph(symbolName: "cloud.sun.rain") == .sunShowers)
    #expect(WeatherGlyph(symbolName: "cloud.bolt.rain") == .thunderstorms)
    #expect(WeatherGlyph(symbolName: "cloud.snow") == .snow)
    #expect(WeatherGlyph(symbolName: "snowflake") == .flurries)
    #expect(WeatherGlyph(symbolName: "cloud.sleet") == .sleet)
    #expect(WeatherGlyph(symbolName: "cloud.hail") == .hail)
}

@Test func glyphIgnoresFillAndNightRain() {
    #expect(WeatherGlyph(symbolName: "cloud.rain.fill") == .rain)
    #expect(WeatherGlyph(symbolName: "cloud.moon.rain") == .rain)
    #expect(WeatherGlyph(symbolName: "cloud.sun.bolt") == .thunderstorms)
}

@Test func glyphNilForRareSymbols() {
    #expect(WeatherGlyph(symbolName: "tornado") == nil)
    #expect(WeatherGlyph(symbolName: "hurricane") == nil)
}

@Test func glyphAssetNames() {
    #expect(WeatherGlyph.partlyCloudyNight.rawValue == "partly-cloudy-night")
    #expect(WeatherGlyph.allCases.count == 17)
}

@Test func everyGlyphHasInkMeasurements() {
    for glyph in WeatherGlyph.allCases {
        #expect(GlyphInk.insets[glyph.rawValue] != nil, "no ink for \(glyph.rawValue)")
    }
}
