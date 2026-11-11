import Foundation

/// One temperature scale shared by every bar, so a cold day sits visibly left.
public struct RangeScale: Sendable {
    public let min: Double
    public let max: Double

    public init(days: [DayForecast]) {
        min = days.map(\.low).min() ?? 0
        max = days.map(\.high).max() ?? 0
    }

    /// The bar's start and end as fractions of the full width.
    public func span(low: Double, high: Double) -> ClosedRange<Double> {
        let width = max - min
        guard width > 0 else { return 0...1 }
        let start = ((low - min) / width).clamped
        let end = ((high - min) / width).clamped
        return Swift.min(start, end)...Swift.max(start, end)
    }
}

private extension Double {
    var clamped: Double { Swift.min(Swift.max(self, 0), 1) }
}
