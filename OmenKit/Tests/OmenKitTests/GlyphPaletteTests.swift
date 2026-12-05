import Testing
@testable import OmenKit

@Test func glyphCloudWithSun() {
    #expect(GlyphPalette.colors(symbolName: "cloud.sun", tone: .muted) == [.text, .gold, .aqua])
}

@Test func glyphCloudWithRain() {
    #expect(GlyphPalette.colors(symbolName: "cloud.rain", tone: .cold) == [.text, .aqua, .aqua])
    #expect(GlyphPalette.colors(symbolName: "cloud.sun.rain", tone: .cold) == [.text, .gold, .aqua])
}

@Test func glyphCloudWithMoonOrFog() {
    #expect(GlyphPalette.colors(symbolName: "cloud.moon", tone: .muted) == [.text, .quiet, .aqua])
    #expect(GlyphPalette.colors(symbolName: "cloud.fog", tone: .muted) == [.text, .quiet, .aqua])
}

@Test func glyphCloudWithBolt() {
    #expect(GlyphPalette.colors(symbolName: "cloud.bolt", tone: .cold) == [.text, .gold, .aqua])
}

@Test func glyphIgnoresFill() {
    #expect(GlyphPalette.colors(symbolName: "cloud.sun.fill", tone: .muted) == [.text, .gold, .aqua])
}

@Test func glyphWithoutCloud() {
    #expect(GlyphPalette.colors(symbolName: "sun.max", tone: .sunny) == [.gold, .gold, .gold])
    #expect(GlyphPalette.colors(symbolName: "moon.stars", tone: .muted) == [.quiet, .text, .text])
    #expect(GlyphPalette.colors(symbolName: "wind", tone: .muted) == [.quiet, .quiet, .quiet])
}
