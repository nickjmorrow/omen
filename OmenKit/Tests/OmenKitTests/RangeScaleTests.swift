import Foundation
import Testing
@testable import OmenKit

private func day(_ low: Double, _ high: Double) -> DayForecast {
    DayForecast(date: .now, low: low, high: high, symbolName: "sun.max", tone: .sunny)
}

@Test func scaleUsesAllDays() {
    let scale = RangeScale(days: [day(39, 57), day(24, 33), day(44, 60)])
    #expect(scale.min == 24)
    #expect(scale.max == 60)
    #expect(scale.span(low: 24, high: 33) == 0...0.25)
}

@Test func scaleDegenerateIsFullWidth() {
    #expect(RangeScale(days: [day(50, 50)]).span(low: 50, high: 50) == 0...1)
    #expect(RangeScale(days: []).span(low: 50, high: 60) == 0...1)
}
