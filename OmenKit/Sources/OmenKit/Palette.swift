import SwiftUI
import WeatherKit

public struct RGB: Equatable, Sendable {
    public let r: Double
    public let g: Double
    public let b: Double

    public init(r: Double, g: Double, b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }

    public init(hex: UInt32) {
        self.init(
            r: Double((hex >> 16) & 0xFF) / 255,
            g: Double((hex >> 8) & 0xFF) / 255,
            b: Double(hex & 0xFF) / 255
        )
    }

    public var color: Color { Color(red: r, green: g, blue: b) }
}

public enum Palette {
    public static let background = RGB(hex: 0x1B1740)
    public static let track = RGB(hex: 0x2B2658)
    public static let text = RGB(hex: 0xECE8F8)
    public static let quiet = RGB(hex: 0x9D94C8)
    public static let aqua = RGB(hex: 0x7FD6CF)
    public static let gold = RGB(hex: 0xF2C94C)
    public static let orchid = RGB(hex: 0xD97BB0)
}

/// Maps a temperature (°F) to a bar color: aqua at 32 and below, gold at 55, orchid at 78 and above.
public enum TemperatureRamp {
    static let stops: [(fahrenheit: Double, rgb: RGB)] = [
        (32, Palette.aqua), (55, Palette.gold), (78, Palette.orchid),
    ]

    public static func rgb(fahrenheit: Double) -> RGB {
        guard let first = stops.first, let last = stops.last else { return Palette.gold }
        if fahrenheit <= first.fahrenheit { return first.rgb }
        if fahrenheit >= last.fahrenheit { return last.rgb }
        if let exact = stops.first(where: { $0.fahrenheit == fahrenheit }) { return exact.rgb }
        for (lower, upper) in zip(stops, stops.dropFirst()) where fahrenheit <= upper.fahrenheit {
            let t = (fahrenheit - lower.fahrenheit) / (upper.fahrenheit - lower.fahrenheit)
            return RGB(
                r: lower.rgb.r + (upper.rgb.r - lower.rgb.r) * t,
                g: lower.rgb.g + (upper.rgb.g - lower.rgb.g) * t,
                b: lower.rgb.b + (upper.rgb.b - lower.rgb.b) * t
            )
        }
        return last.rgb
    }
}

public extension Tone {
    var rgb: RGB {
        switch self {
        case .cold: Palette.aqua
        case .sunny: Palette.gold
        case .muted: Palette.quiet
        }
    }

    init(condition: WeatherCondition, isDaylight: Bool) {
        switch condition {
        case .blizzard, .blowingSnow, .drizzle, .flurries, .freezingDrizzle, .freezingRain, .frigid,
             .hail, .heavyRain, .heavySnow, .hurricane, .isolatedThunderstorms, .rain,
             .scatteredThunderstorms, .sleet, .snow, .strongStorms, .sunFlurries, .sunShowers,
             .thunderstorms, .tropicalStorm, .wintryMix:
            self = .cold
        case .clear, .mostlyClear, .hot:
            self = isDaylight ? .sunny : .muted
        default:
            self = .muted
        }
    }
}

/// Colors for a weather glyph's layers, for `.symbolRenderingMode(.palette)`.
/// SF Symbols colors the cloud (or the whole shape) first, then the sun, moon or precipitation,
/// then the rain under a sun or moon.
public enum GlyphPalette {
    public static func colors(symbolName: String, tone: Tone) -> [RGB] {
        let parts = symbolName.split(separator: ".").filter { $0 != "fill" }
        switch parts.first {
        case "cloud":
            let second: RGB = switch parts.dropFirst().first {
            case "sun", "bolt": Palette.gold
            case "moon", "fog": Palette.quiet
            default: Palette.aqua
            }
            return [Palette.text, second, Palette.aqua]
        case "sun":
            return [Palette.gold, Palette.gold, Palette.gold]
        case "moon":
            return [Palette.quiet, Palette.text, Palette.text]
        default:
            return [tone.rgb, tone.rgb, tone.rgb]
        }
    }
}
