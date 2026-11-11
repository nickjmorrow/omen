import CoreLocation
import Foundation
import WeatherKit

public enum OmenError: Error {
    case noData
}

public enum OmenWeather {
    public static func fetch(_ location: SavedLocation) async throws -> Forecast {
        let (current, daily, hourly) = try await WeatherService.shared.weather(
            for: CLLocation(latitude: location.latitude, longitude: location.longitude),
            including: .current, .daily, .hourly
        )
        let days = daily.forecast.map { day in
            DayForecast(
                date: day.date,
                low: day.lowTemperature.converted(to: .fahrenheit).value,
                high: day.highTemperature.converted(to: .fahrenheit).value,
                symbolName: day.symbolName,
                tone: Tone(condition: day.condition, isDaylight: true)
            )
        }
        guard !days.isEmpty else { throw OmenError.noData }
        let now = Date.now
        let hours = hourly.forecast
            .filter { $0.date >= now.addingTimeInterval(-3600) }
            .prefix(48)
            .map { hour in
                HourForecast(
                    date: hour.date,
                    temperature: hour.temperature.converted(to: .fahrenheit).value,
                    symbolName: hour.symbolName,
                    tone: Tone(condition: hour.condition, isDaylight: hour.isDaylight)
                )
            }
        return Forecast(
            fetchedAt: now,
            current: current.temperature.converted(to: .fahrenheit).value,
            conditionText: current.condition.description,
            symbolName: current.symbolName,
            tone: Tone(condition: current.condition, isDaylight: current.isDaylight),
            days: days,
            hourly: Array(hours)
        )
    }
}
