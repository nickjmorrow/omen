import SharedUI
import SwiftUI
import WeatherKit

/// Omen's names for the colors of `SharedTheme.omen`. The values live in SharedUI; these are plain
/// `Color`s for code that draws outside a view's environment (the widget, shapes, canvases).
public enum Palette {
    static let shared = SharedTheme.omen

    public static let background = shared.color(.background)
    public static let track = shared.color(.line)
    public static let text = shared.color(.text)
    public static let quiet = shared.color(.dim)
    public static let aqua = shared.color(extra: "aqua")
    public static let gold = shared.color(extra: "gold")
    public static let orchid = shared.color(extra: "orchid")

    // The engraved plate the home-screen widgets share.
    /// The widget's ground.
    public static let ink = shared.color(extra: "plateInk")
    /// Every line of the diagram, and highs.
    public static let brass = shared.color(extra: "brass")
    /// Primary text and symbols.
    public static let bone = shared.color(extra: "bone")
    /// Secondary text.
    public static let muted = shared.color(extra: "plateMuted")
    /// The one hot accent: a clear sun's center.
    public static let ember = shared.color(extra: "ember")
    /// The "Brewing" eyebrow.
    public static let moonsilver = shared.color(extra: "moonsilver")
    /// Lows, rain and snow.
    public static let verdigris = shared.color(extra: "verdigris")
}

/// Maps a temperature (°F) to a bar color: aqua at 32 and below, gold at 55, orchid at 78 and above.
public enum TemperatureRamp {
    static let stops: [(fahrenheit: Double, rgb: RGB)] = [
        (32, number("aqua")), (55, number("gold")), (78, number("orchid")),
    ]

    /// The theme's number for one of Omen's colors; a ramp needs numbers to blend.
    static func number(_ name: String) -> RGB {
        Palette.shared.extra(name, for: .dark) ?? Palette.shared.swatch(for: .dark)[.accent]
    }

    public static func rgb(fahrenheit: Double) -> RGB {
        guard let first = stops.first, let last = stops.last else { return number("gold") }
        if fahrenheit <= first.fahrenheit { return first.rgb }
        if fahrenheit >= last.fahrenheit { return last.rgb }
        if let exact = stops.first(where: { $0.fahrenheit == fahrenheit }) { return exact.rgb }
        for (lower, upper) in zip(stops, stops.dropFirst()) where fahrenheit <= upper.fahrenheit {
            let t = (fahrenheit - lower.fahrenheit) / (upper.fahrenheit - lower.fahrenheit)
            return blend(lower.rgb, upper.rgb, t)
        }
        return last.rgb
    }

    private static func blend(_ from: RGB, _ to: RGB, _ t: Double) -> RGB {
        func channel(_ a: Double, _ b: Double) -> UInt32 { UInt32(((a + (b - a) * t) * 255).rounded()) }
        return RGB(channel(from.red, to.red) << 16 | channel(from.green, to.green) << 8 | channel(from.blue, to.blue))
    }
}

/// One of the colors a weather glyph's layers take.
public enum GlyphTint: Equatable, Sendable {
    case text, quiet, aqua, gold

    public var color: Color {
        switch self {
        case .text: Palette.text
        case .quiet: Palette.quiet
        case .aqua: Palette.aqua
        case .gold: Palette.gold
        }
    }
}

public extension Tone {
    var tint: GlyphTint {
        switch self {
        case .cold: .aqua
        case .sunny: .gold
        case .muted: .quiet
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
    public static func colors(symbolName: String, tone: Tone) -> [GlyphTint] {
        let parts = symbolName.split(separator: ".").filter { $0 != "fill" }
        switch parts.first {
        case "cloud":
            let second: GlyphTint = switch parts.dropFirst().first {
            case "sun", "bolt": .gold
            case "moon", "fog": .quiet
            default: .aqua
            }
            return [.text, second, .aqua]
        case "sun":
            return [.gold, .gold, .gold]
        case "moon":
            return [.quiet, .text, .text]
        default:
            return [tone.tint, tone.tint, tone.tint]
        }
    }
}
