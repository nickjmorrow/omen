import Foundation

public enum TemperatureText {
    /// "48°" in the locale's units; the input is always °F.
    public static func format(_ fahrenheit: Double, locale: Locale = .current) -> String {
        let measurement = Measurement(value: fahrenheit, unit: UnitTemperature.fahrenheit)
        let text = measurement.formatted(
            .measurement(width: .narrow, usage: .weather, numberFormatStyle: .number.precision(.fractionLength(0)))
                .locale(locale)
        )
        let compact = String(text.unicodeScalars.filter { !CharacterSet.whitespaces.contains($0) })
            .replacingOccurrences(of: "°F", with: "°")
            .replacingOccurrences(of: "°C", with: "°")
        // Values just below zero round to "-0°"; show them as "0°".
        return compact == "-0°" || compact == "\u{2212}0°" ? "0°" : compact
    }
}
