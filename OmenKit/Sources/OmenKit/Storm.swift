import Foundation

/// The next rain, snow or storm the forecast holds, for the widget's "Brewing" column.
public struct Storm: Equatable, Sendable {
    public enum When: Equatable, Sendable {
        /// Happening now; `until` is the first dry hour, or nil if none is in the hourly forecast.
        case now(until: Date?)
        /// Starts at this hour (within the hourly forecast, about two days).
        case at(Date)
        /// Expected on this day (beyond the hourly forecast), time unknown.
        case on(Date)
    }

    public let symbolName: String
    public let when: When

    public init(symbolName: String, when: When) {
        self.symbolName = symbolName
        self.when = when
    }

    /// Any precipitation counts as a storm here, plus the severe conditions Omen has no glyph for.
    public static func isStormy(symbolName: String) -> Bool {
        if let glyph = WeatherGlyph(symbolName: symbolName) {
            return [.drizzle, .rain, .heavyRain, .sunShowers, .thunderstorms, .snow, .flurries, .sleet, .hail].contains(glyph)
        }
        return ["tornado", "hurricane", "tropicalstorm"].contains(symbolName.split(separator: ".").first.map(String.init))
    }
}

public extension Forecast {
    /// The next storm as of `now`: hourly where the hourly forecast reaches, daily beyond it.
    func nextStorm(at now: Date, calendar: Calendar = .current) -> Storm? {
        let ahead = hourly.filter { $0.date > now }
        if Storm.isStormy(symbolName: symbolName) {
            let dry = ahead.first { !Storm.isStormy(symbolName: $0.symbolName) }
            return Storm(symbolName: symbolName, when: .now(until: dry?.date))
        }
        if let hour = ahead.first(where: { Storm.isStormy(symbolName: $0.symbolName) }) {
            return Storm(symbolName: hour.symbolName, when: .at(hour.date))
        }
        // Days the hourly forecast covers have already been checked hour by hour.
        let firstUncovered = hourly.last.flatMap { calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: $0.date)) }
            ?? calendar.startOfDay(for: now)
        let day = days.prefix(6).first { $0.date >= firstUncovered && Storm.isStormy(symbolName: $0.symbolName) }
        return day.map { Storm(symbolName: $0.symbolName, when: .on($0.date)) }
    }
}
