import Foundation
import Testing
@testable import OmenKit

private let calendar = Calendar(identifier: .gregorian)
private let start = calendar.date(from: DateComponents(year: 2026, month: 10, day: 27))!

private func forecast(days: Int, hours: Int, fetchedAt: Date = start) -> Forecast {
    Forecast(
        fetchedAt: fetchedAt, current: 48, conditionText: "Showers", symbolName: "cloud.rain", tone: .cold,
        days: (0..<days).map {
            DayForecast(date: calendar.date(byAdding: .day, value: $0, to: start)!, low: 40, high: 50, symbolName: "cloud", tone: .muted)
        },
        hourly: (0..<hours).map {
            HourForecast(date: start.addingTimeInterval(Double($0) * 3600), temperature: 48, symbolName: "cloud", tone: .muted)
        }
    )
}

@Test func asOfDropsPastDays() throws {
    let morning = calendar.date(byAdding: .hour, value: 33, to: start)!   // next day, 9am
    let sliced = try #require(forecast(days: 8, hours: 0).asOf(morning, calendar: calendar))
    #expect(sliced.today?.date == calendar.date(byAdding: .day, value: 1, to: start))
    #expect(sliced.next.count == 5)
    #expect(sliced.next.first?.date == calendar.date(byAdding: .day, value: 2, to: start))
}

@Test func asOfNilWhenNoToday() {
    let later = calendar.date(byAdding: .day, value: 10, to: start)!
    #expect(forecast(days: 3, hours: 0).asOf(later, calendar: calendar) == nil)
}

@Test func asOfDropsPastHours() throws {
    let sliced = try #require(forecast(days: 1, hours: 6).asOf(start.addingTimeInterval(3 * 3600 + 60), calendar: calendar))
    #expect(sliced.hourly.first?.date == start.addingTimeInterval(3 * 3600))   // the hour we are in
}

@Test func staleAfterAnHour() {
    let f = forecast(days: 1, hours: 0)
    #expect(!f.isStale(at: start.addingTimeInterval(30 * 60)))
    #expect(f.isStale(at: start.addingTimeInterval(2 * 3600)))
}
