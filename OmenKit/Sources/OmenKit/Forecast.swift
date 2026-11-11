import Foundation

/// The color family a condition is drawn in: aqua, gold or lavender.
public enum Tone: String, Codable, Sendable {
    case cold, sunny, muted
}

public struct DayForecast: Codable, Equatable, Sendable {
    public let date: Date
    public let low: Double
    public let high: Double
    public let symbolName: String
    public let tone: Tone

    public init(date: Date, low: Double, high: Double, symbolName: String, tone: Tone) {
        self.date = date
        self.low = low
        self.high = high
        self.symbolName = symbolName
        self.tone = tone
    }
}

public struct HourForecast: Codable, Equatable, Sendable {
    public let date: Date
    public let temperature: Double
    public let symbolName: String
    public let tone: Tone

    public init(date: Date, temperature: Double, symbolName: String, tone: Tone) {
        self.date = date
        self.temperature = temperature
        self.symbolName = symbolName
        self.tone = tone
    }
}

/// Everything the widget and app show. Temperatures are always °F.
/// Holds every day and hour fetched; `asOf(_:)` slices them for the moment they're shown.
public struct Forecast: Codable, Equatable, Sendable {
    public let fetchedAt: Date
    public let current: Double
    public let conditionText: String
    public let symbolName: String
    public let tone: Tone
    public let days: [DayForecast]
    public let hourly: [HourForecast]

    public init(
        fetchedAt: Date, current: Double, conditionText: String, symbolName: String, tone: Tone,
        days: [DayForecast], hourly: [HourForecast]
    ) {
        self.fetchedAt = fetchedAt
        self.current = current
        self.conditionText = conditionText
        self.symbolName = symbolName
        self.tone = tone
        self.days = days
        self.hourly = hourly
    }

    public var today: DayForecast? { days.first }
    public var next: [DayForecast] { Array(days.dropFirst().prefix(5)) }

    /// The forecast as it should read at `date`: days from that date's start, hours from an hour before.
    /// Nil when none of the days is `date`'s day.
    public func asOf(_ date: Date, calendar: Calendar = .current) -> Forecast? {
        let remaining = days.filter { calendar.startOfDay(for: $0.date) >= calendar.startOfDay(for: date) }
        guard let first = remaining.first, calendar.isDate(first.date, inSameDayAs: date) else { return nil }
        return Forecast(
            fetchedAt: fetchedAt, current: current, conditionText: conditionText, symbolName: symbolName, tone: tone,
            days: remaining,
            hourly: hourly.filter { $0.date > date.addingTimeInterval(-3600) }
        )
    }

    /// True once the forecast is more than an hour old.
    public func isStale(at date: Date) -> Bool {
        date.timeIntervalSince(fetchedAt) > 3600
    }
}
