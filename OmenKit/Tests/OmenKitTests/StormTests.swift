import Foundation
import Testing
@testable import OmenKit

private let calendar = Calendar(identifier: .gregorian)
private let start = calendar.date(from: DateComponents(year: 2026, month: 10, day: 27))!   // midnight
private let noon = start.addingTimeInterval(12 * 3600)

/// A forecast fetched at midnight: 48 hours (symbols by hour offset, "cloud" otherwise) and 6 days.
private func forecast(current: String = "cloud", hours: [Int: String] = [:], days: [Int: String] = [:]) -> Forecast {
    Forecast(
        fetchedAt: start, current: 48, conditionText: "", symbolName: current, tone: .muted,
        days: (0..<6).map {
            DayForecast(date: calendar.date(byAdding: .day, value: $0, to: start)!, low: 40, high: 50, symbolName: days[$0] ?? "cloud", tone: .muted)
        },
        hourly: (0..<48).map {
            HourForecast(date: start.addingTimeInterval(Double($0) * 3600), temperature: 48, symbolName: hours[$0] ?? "cloud", tone: .muted)
        }
    )
}

@Test func stormLaterToday() {
    let storm = forecast(hours: [15: "cloud.bolt.rain"]).nextStorm(at: noon, calendar: calendar)
    #expect(storm == Storm(symbolName: "cloud.bolt.rain", when: .at(start.addingTimeInterval(15 * 3600))))
}

@Test func stormSkipsPastHours() {
    let storm = forecast(hours: [9: "cloud.rain", 30: "cloud.snow"]).nextStorm(at: noon, calendar: calendar)
    #expect(storm == Storm(symbolName: "cloud.snow", when: .at(start.addingTimeInterval(30 * 3600))))
}

@Test func stormNowUntilItStops() {
    let storm = forecast(current: "cloud.rain", hours: [12: "cloud.rain", 13: "cloud.rain"]).nextStorm(at: noon, calendar: calendar)
    #expect(storm == Storm(symbolName: "cloud.rain", when: .now(until: start.addingTimeInterval(14 * 3600))))
}

@Test func stormNowWithNoEndInSight() {
    let all = Dictionary(uniqueKeysWithValues: (0..<48).map { ($0, "cloud.rain") })
    let storm = forecast(current: "cloud.rain", hours: all).nextStorm(at: noon, calendar: calendar)
    #expect(storm == Storm(symbolName: "cloud.rain", when: .now(until: nil)))
}

@Test func stormFromDailyBeyondTheHours() {
    // Hours cover days 0 and 1; a rainy day 1 summary is overruled by its dry hours, day 4 is not.
    let storm = forecast(days: [1: "cloud.rain", 4: "cloud.snow"]).nextStorm(at: noon, calendar: calendar)
    #expect(storm == Storm(symbolName: "cloud.snow", when: .on(calendar.date(byAdding: .day, value: 4, to: start)!)))
}

@Test func noStormWhenDry() {
    #expect(forecast(hours: [20: "sun.max", 21: "wind"]).nextStorm(at: noon, calendar: calendar) == nil)
}

@Test func stormyIncludesSnowAndSevere() {
    #expect(Storm.isStormy(symbolName: "cloud.snow"))
    #expect(Storm.isStormy(symbolName: "snowflake"))
    #expect(Storm.isStormy(symbolName: "tornado"))
    #expect(!Storm.isStormy(symbolName: "cloud.fog"))
    #expect(!Storm.isStormy(symbolName: "wind"))
}
