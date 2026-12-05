import SharedUI
import Testing
import WeatherKit
@testable import OmenKit

private let aqua = RGB(0x7FD6CF), gold = RGB(0xF2C94C), orchid = RGB(0xD97BB0)

private func close(_ a: RGB, _ b: RGB) -> Bool {
    abs(a.red - b.red) < 0.005 && abs(a.green - b.green) < 0.005 && abs(a.blue - b.blue) < 0.005
}

@Test func rampClampsCold() {
    #expect(TemperatureRamp.rgb(fahrenheit: 10) == aqua)
}

@Test func rampStopsExact() {
    #expect(TemperatureRamp.rgb(fahrenheit: 32) == aqua)
    #expect(TemperatureRamp.rgb(fahrenheit: 55) == gold)
    #expect(TemperatureRamp.rgb(fahrenheit: 78) == orchid)
}

@Test func rampClampsHot() {
    #expect(TemperatureRamp.rgb(fahrenheit: 100) == orchid)
}

@Test func rampInterpolates() {
    // Halfway between aqua 7FD6CF and gold F2C94C, to the nearest step.
    #expect(close(TemperatureRamp.rgb(fahrenheit: 43.5), RGB(0xB9D08E)))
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
