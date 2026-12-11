import AppKit
import SwiftUI
import Testing
import WeatherKit
@testable import OmenKit

/// The line under the temperature must show every condition WeatherKit can name whole, at the narrowest
/// medium widget iOS 26 draws (329 pt wide, where the plate's grid is 338).
@MainActor
struct ConditionFitTests {
    private static let narrowest = SummaryText.width * 329 / PlateGrid.design.width

    /// The width of `text` in the widget's face, New York, at `size`.
    private static func width(_ text: String, size: CGFloat) -> CGFloat {
        let serif = NSFont.systemFont(ofSize: size).fontDescriptor.withDesign(.serif)!
        let font = NSFont(descriptor: serif, size: size)!
        return NSAttributedString(string: text, attributes: [.font: font]).size().width
    }

    @Test func aFreshForecastFitsEveryConditionOnOneLineOrTwo() {
        for condition in WeatherCondition.allCases.map(\.description) {
            let fitsOneLine = Self.width(condition, size: 10) <= Self.narrowest
            let fitsWrapped = SummaryText.wrapped(condition)
                .allSatisfy { Self.width($0, size: SummaryText.wrappedSize) <= Self.narrowest }
            #expect(fitsOneLine || fitsWrapped, "\(condition)")
        }
    }

    @Test func anOldForecastFitsEveryConditionOnOneLineAboveTheFloor() {
        for condition in WeatherCondition.allCases.map(\.description) {
            #expect(Self.width(condition, size: 10) * SummaryText.floor <= Self.narrowest, "\(condition)")
        }
    }

    @Test func wrapsAtTheFirstSpace() {
        #expect(SummaryText.wrapped("Scattered Thunderstorms") == ["Scattered", "Thunderstorms"])
        #expect(SummaryText.wrapped("Clear") == ["Clear"])
    }

    /// Writes the plate with a short, a long and the longest condition, fresh and old, into
    /// `OMEN_RENDER_DIR` as PNGs, for a look by eye. Does nothing when that isn't set.
    @Test func rendersLongConditions() throws {
        guard let directory = ProcessInfo.processInfo.environment["OMEN_RENDER_DIR"] else { return }
        let sample = Forecast.sample
        let conditions = ["Showers", "Partly Cloudy", "Mostly Cloudy", "Freezing Drizzle", "Thunderstorm", "Scattered Thunderstorms"]
        for width in [PlateGrid.design.width, 329, 364] {
            for condition in conditions {
                for stale in [false, true] {
                    let forecast = Forecast(
                        fetchedAt: sample.fetchedAt, current: sample.current, conditionText: condition,
                        symbolName: "cloud.sun", tone: sample.tone, days: sample.days, hourly: sample.hourly
                    )
                    let plate = MediumWidgetView(forecast: forecast, showsAge: stale)
                        .frame(width: width, height: (width * 158 / 338).rounded())
                        .plateFrame()
                        .background(Palette.ink)
                    let renderer = ImageRenderer(content: plate)
                    renderer.scale = 3
                    let image = try #require(renderer.cgImage)
                    let png = try #require(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))
                    let name = "\(condition.lowercased().replacingOccurrences(of: " ", with: "-"))-\(Int(width))\(stale ? "-old" : "").png"
                    try png.write(to: URL(fileURLWithPath: directory).appendingPathComponent(name))
                }
            }
        }
    }
}
