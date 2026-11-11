import CoreText
import SwiftUI

/// The medium widget's content. The caller supplies the indigo background and the 16 pt margins.
/// Every column's visible ink, not its frame, sits on those margins, and the two gaps between
/// columns are equal.
public struct MediumWidgetView: View {
    let forecast: Forecast
    let showsAge: Bool
    let now: Date

    /// `showsAge` adds a quiet "as of" line, for when the forecast shown is an old cache.
    /// `now` is the moment shown, for the storm column.
    public init(forecast: Forecast, showsAge: Bool = false, now: Date = .now) {
        self.forecast = forecast
        self.showsAge = showsAge
        self.now = now
    }

    public var body: some View {
        if let today = forecast.today {
            HStack(alignment: .top, spacing: 0) {
                TodayColumn(forecast: forecast, today: today, showsAge: showsAge)
                Spacer(minLength: 8)
                DaysColumn(days: forecast.next)
                Spacer(minLength: 8)
                StormColumn(storm: forecast.nextStorm(at: now), now: now)
            }
        } else {
            WidgetMessageView("Couldn't fetch weather.")
        }
    }
}

/// Where a line of system-font text puts its ink inside its frame.
enum TextInk {
    private static func font(_ size: CGFloat) -> CTFont {
        CTFontCreateUIFontForLanguage(.system, size, nil) ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
    }
    /// Space above capitals and digits.
    static func top(_ size: CGFloat) -> CGFloat { let f = font(size); return CTFontGetAscent(f) - CTFontGetCapHeight(f) }
    /// Space below the baseline.
    static func bottom(_ size: CGFloat) -> CGFloat { CTFontGetDescent(font(size)) }
}

/// A glyph whose frame hugs its visible ink on the given edges.
private struct InkGlyph: View {
    let symbolName: String
    let tone: Tone
    let size: CGFloat
    let edges: Edge.Set

    var body: some View {
        let ink = WeatherGlyphView.ink(symbolName: symbolName)
        WeatherGlyphView(symbolName: symbolName, tone: tone)
            .frame(width: size, height: size)
            .padding(.top, edges.contains(.top) ? -ink.top * size : 0)
            .padding(.leading, edges.contains(.leading) ? -ink.leading * size : 0)
            .padding(.bottom, edges.contains(.bottom) ? -ink.bottom * size : 0)
            .padding(.trailing, edges.contains(.trailing) ? -ink.trailing * size : 0)
    }
}

private func warmth(_ fahrenheit: Double) -> Color { TemperatureRamp.rgb(fahrenheit: fahrenheit).color }

private struct TodayColumn: View {
    let forecast: Forecast
    let today: DayForecast
    let showsAge: Bool

    var body: some View {
        let lastSize: CGFloat = showsAge ? 10 : 12
        VStack(alignment: .leading, spacing: 0) {
            InkGlyph(symbolName: forecast.symbolName, tone: forecast.tone, size: 62, edges: .all)
            Spacer(minLength: 6)
            // Big text carries a lot of air above its digits; tuck it up under the glyph.
            Text(TemperatureText.format(forecast.current))
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Palette.text.color)
                .padding(.top, -6)
            Text(forecast.conditionText)
                .font(.system(size: 12))
                .foregroundStyle(Palette.text.color)
                .lineLimit(1)
                .frame(maxWidth: 110, alignment: .leading)
            (Text(TemperatureText.format(today.low)).foregroundStyle(warmth(today.low))
                + Text(" to ").foregroundStyle(Palette.quiet.color)
                + Text(TemperatureText.format(today.high)).foregroundStyle(warmth(today.high)))
                .font(.system(size: 12))
            if showsAge {
                Text("as of \(forecast.fetchedAt.formatted(.dateTime.weekday(.abbreviated).hour().minute()))")
                    .font(.system(size: 10))
                    .foregroundStyle(Palette.quiet.color)
            }
        }
        // As wide as its content (long conditions truncate at 110 pt), so the gaps measure from the ink.
        .fixedSize(horizontal: true, vertical: false)
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.bottom, -TextInk.bottom(lastSize))
    }
}

private struct DaysColumn: View {
    let days: [DayForecast]
    private let glyph: CGFloat = 26
    private let textSize: CGFloat = 13

    var body: some View {
        // Rows are as tall as their glyph; the column's top and bottom ink is the first and last row's.
        let first = days.first.map { WeatherGlyphView.ink(symbolName: $0.symbolName).top * glyph } ?? 0
        let baselineGap = (glyph - lineHeight) / 2 + TextInk.bottom(textSize)
        let last = days.last.map { min(WeatherGlyphView.ink(symbolName: $0.symbolName).bottom * glyph, baselineGap) } ?? 0
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.element.date) { index, day in
                if index > 0 { Spacer(minLength: 0) }
                DayRow(day: day, glyph: glyph)
            }
        }
        .font(.system(size: textSize))
        .frame(maxHeight: .infinity)
        .padding(.top, -first)
        .padding(.bottom, -last)
    }

    private var lineHeight: CGFloat {
        let f = CTFontCreateUIFontForLanguage(.system, textSize, nil)!
        return CTFontGetAscent(f) + CTFontGetDescent(f) + CTFontGetLeading(f)
    }
}

private struct DayRow: View {
    let day: DayForecast
    let glyph: CGFloat

    var body: some View {
        HStack(spacing: 6) {
            Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                .foregroundStyle(Palette.quiet.color)
                .frame(width: 30, alignment: .leading)
            WeatherGlyphView(symbolName: day.symbolName, tone: day.tone)
                .frame(width: glyph, height: glyph)
            Text(TemperatureText.format(day.low))
                .foregroundStyle(warmth(day.low))
                .frame(width: 27, alignment: .trailing)
            Text(TemperatureText.format(day.high))
                .foregroundStyle(warmth(day.high))
                .frame(width: 27, alignment: .trailing)
        }
        .lineLimit(1)
        .frame(height: glyph)
    }
}

/// "Brewing": the next rain, snow or storm, or "All quiet" when the week is dry.
private struct StormColumn: View {
    let storm: Storm?
    let now: Date

    var body: some View {
        let (label, symbol, day, detail) = lines
        VStack(spacing: 0) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Palette.quiet.color)
            Spacer(minLength: 4)
            InkGlyph(symbolName: symbol, tone: .muted, size: 40, edges: [.leading, .trailing])
            Spacer(minLength: 4)
            Text(day)
                .font(.system(size: 13))
                .foregroundStyle(Palette.text.color)
            if let detail {
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.quiet.color)
            }
        }
        .lineLimit(1)
        .fixedSize(horizontal: true, vertical: false)
        .frame(maxHeight: .infinity)
        .padding(.top, -TextInk.top(11))
        .padding(.bottom, -TextInk.bottom(detail == nil ? 13 : 11))
    }

    private var lines: (String, String, String, String?) {
        let hour = { (date: Date) in date.formatted(.dateTime.hour()) }
        let weekday = { (date: Date) in
            Calendar.current.isDate(date, inSameDayAs: now) ? "Today" : date.formatted(.dateTime.weekday(.abbreviated))
        }
        guard let storm else { return ("All quiet", "moon.stars", "Dry", "all week") }
        switch storm.when {
        case .now(let until): return ("Brewing", storm.symbolName, "Now", until.map { "till \(hour($0))" } ?? "all day")
        case .at(let date): return ("Brewing", storm.symbolName, weekday(date), hour(date))
        case .on(let date): return ("Brewing", storm.symbolName, weekday(date), nil)
        }
    }
}

/// Shown in place of the forecast when there's nothing to show.
public struct WidgetMessageView: View {
    let message: String

    public init(_ message: String) {
        self.message = message
    }

    public var body: some View {
        Text(message)
            .font(.system(size: 14))
            .foregroundStyle(Palette.quiet.color)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
