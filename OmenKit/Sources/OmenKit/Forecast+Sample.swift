import Foundation

public extension Forecast {
    /// The mockup's week, for previews, placeholders and the simulator check.
    static let sample = makeSample(days: 5, hours: 12)
    /// A short forecast, to check the layout copes with fewer days and hours.
    static let sampleShort = makeSample(days: 3, hours: 4)

    private static func makeSample(days: Int, hours: Int) -> Forecast {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: .now)
        let week: [(Double, Double, String, Tone)] = [
            (39, 57, "sun.max", .sunny), (44, 60, "cloud.rain", .cold), (40, 51, "wind", .muted),
            (24, 33, "snowflake", .cold), (30, 45, "cloud", .muted),
        ]
        let next = week.prefix(days).enumerated().map { index, entry in
            DayForecast(
                date: calendar.date(byAdding: .day, value: index + 1, to: start)!,
                low: entry.0, high: entry.1, symbolName: entry.2, tone: entry.3
            )
        }
        let hourly = (0..<hours).map { hour in
            HourForecast(
                date: Date.now.addingTimeInterval(Double(hour) * 3600),
                temperature: 48 + Double(min(hour, 6)),
                symbolName: hour < 2 ? "cloud" : "cloud.rain",
                tone: hour < 2 ? .muted : .cold
            )
        }
        return Forecast(
            fetchedAt: .now, current: 48, conditionText: "Showers", symbolName: "cloud.rain", tone: .cold,
            days: [DayForecast(date: start, low: 41, high: 54, symbolName: "cloud.rain", tone: .cold)] + next,
            hourly: hourly
        )
    }
}
