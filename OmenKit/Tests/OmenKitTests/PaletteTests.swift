import Testing
import WeatherKit
@testable import OmenKit

private func close(_ a: RGB, _ b: RGB) -> Bool {
    abs(a.r - b.r) < 0.001 && abs(a.g - b.g) < 0.001 && abs(a.b - b.b) < 0.001
}

@Test func rampClampsCold() {
    #expect(TemperatureRamp.rgb(fahrenheit: 10) == Palette.aqua)
}

@Test func rampStopsExact() {
    #expect(TemperatureRamp.rgb(fahrenheit: 32) == Palette.aqua)
    #expect(TemperatureRamp.rgb(fahrenheit: 55) == Palette.gold)
    #expect(TemperatureRamp.rgb(fahrenheit: 78) == Palette.orchid)
}

@Test func rampClampsHot() {
    #expect(TemperatureRamp.rgb(fahrenheit: 100) == Palette.orchid)
}

@Test func rampInterpolates() {
    let a = Palette.aqua, g = Palette.gold
    let mid = RGB(r: (a.r + g.r) / 2, g: (a.g + g.g) / 2, b: (a.b + g.b) / 2)
    #expect(close(TemperatureRamp.rgb(fahrenheit: 43.5), mid))
}

@Test func toneMapping() {
    for condition: WeatherCondition in [.rain, .snow, .thunderstorms, .sleet, .drizzle] {
        #expect(Tone(condition: condition, isDaylight: true) == .cold)
    }
    #expect(Tone(condition: .clear, isDaylight: true) == .sunny)
    #expect(Tone(condition: .mostlyClear, isDaylight: true) == .sunny)
    #expect(Tone(condition: .clear, isDaylight: false) == .muted)
    for condition: WeatherCondition in [.cloudy, .windy, .foggy, .partlyCloudy] {
        #expect(Tone(condition: condition, isDaylight: true) == .muted)
    }
}
