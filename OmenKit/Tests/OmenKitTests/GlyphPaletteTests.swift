import Testing
@testable import OmenKit

@Test func glyphCloudWithSun() {
    #expect(GlyphPalette.colors(symbolName: "cloud.sun", tone: .muted) == [Palette.text, Palette.gold, Palette.aqua])
}

@Test func glyphCloudWithRain() {
    #expect(GlyphPalette.colors(symbolName: "cloud.rain", tone: .cold) == [Palette.text, Palette.aqua, Palette.aqua])
    #expect(GlyphPalette.colors(symbolName: "cloud.sun.rain", tone: .cold) == [Palette.text, Palette.gold, Palette.aqua])
}

@Test func glyphCloudWithMoonOrFog() {
    #expect(GlyphPalette.colors(symbolName: "cloud.moon", tone: .muted) == [Palette.text, Palette.quiet, Palette.aqua])
    #expect(GlyphPalette.colors(symbolName: "cloud.fog", tone: .muted) == [Palette.text, Palette.quiet, Palette.aqua])
}

@Test func glyphCloudWithBolt() {
    #expect(GlyphPalette.colors(symbolName: "cloud.bolt", tone: .cold) == [Palette.text, Palette.gold, Palette.aqua])
}

@Test func glyphIgnoresFill() {
    #expect(GlyphPalette.colors(symbolName: "cloud.sun.fill", tone: .muted) == [Palette.text, Palette.gold, Palette.aqua])
}

@Test func glyphWithoutCloud() {
    #expect(GlyphPalette.colors(symbolName: "sun.max", tone: .sunny) == [Palette.gold, Palette.gold, Palette.gold])
    #expect(GlyphPalette.colors(symbolName: "moon.stars", tone: .muted) == [Palette.quiet, Palette.text, Palette.text])
    #expect(GlyphPalette.colors(symbolName: "wind", tone: .muted) == [Palette.quiet, Palette.quiet, Palette.quiet])
}
