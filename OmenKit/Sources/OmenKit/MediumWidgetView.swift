import SharedUI
import SwiftUI

/// The medium widget, engraved as a plate: the dial with the sky now, the week as a ruled table, and the
/// storm column. Laid out full bleed (no content margins) on the plate's 338 x 158 pt grid, the medium
/// widget on a 6.1" iPhone, and stretched to the widget's real size. The caller adds the ink ground and
/// the frame (`plateFrame()`).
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
            GeometryReader { geometry in
                let grid = PlateGrid(size: geometry.size)
                ZStack(alignment: .topLeading) {
                    Color.clear
                    Dividers(grid: grid)
                    TodayColumn(forecast: forecast, today: today, showsAge: showsAge, grid: grid)
                    DaysTable(days: forecast.next, grid: grid)
                    StormColumn(storm: forecast.nextStorm(at: now), now: now, grid: grid)
                }
            }
        } else {
            WidgetMessageView("Couldn't fetch weather.")
        }
    }
}

extension Font {
    /// The widget's face: New York, the system serif. Fixed size, so a larger text setting can't push
    /// the columns out of the widget.
    static func omen(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .drawing(size: size, weight: weight, design: .serif)
    }

    /// The plate's eyebrow: small sans capitals.
    static let eyebrow = Font.drawing(size: 8.5, weight: .medium)
}

/// Maps the plate's 338 x 158 pt design grid onto the widget's real size.
public struct PlateGrid {
    /// The medium widget on a 6.1" iPhone, which the plate is drawn for.
    public static let design = CGSize(width: 338, height: 158)

    let size: CGSize
    func x(_ value: CGFloat) -> CGFloat { value * size.width / Self.design.width }
    func y(_ value: CGFloat) -> CGFloat { value * size.height / Self.design.height }
    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: self.x(x), y: self.y(y)) }
}

private let brass = Palette.brass

extension View {
    /// Sets this text so its first baseline sits at `baseline` and its `anchor` (leading, center or
    /// trailing) at `x`, in a top-leading ZStack that fills the widget.
    func place(x: CGFloat, baseline: CGFloat, anchor: HorizontalAlignment = .leading) -> some View {
        alignmentGuide(.leading) { $0[anchor] - x }
            .alignmentGuide(.top) { $0[.firstTextBaseline] - baseline }
    }

    /// Draws `line`, `width` wide, centered on this text with its baseline `drop` below this text's.
    /// It takes no room of its own.
    func hanging(_ line: some View, width: CGFloat, drop: CGFloat) -> some View {
        alignmentGuide(.top) { $0[.firstTextBaseline] }
            .overlay(alignment: .top) {
                line.frame(width: width).alignmentGuide(.top) { $0[.firstTextBaseline] - drop }
            }
    }

    /// Centers this view on `point`, in a top-leading ZStack that fills the widget.
    func center(on point: CGPoint) -> some View {
        alignmentGuide(.leading) { $0[HorizontalAlignment.center] - point.x }
            .alignmentGuide(.top) { $0[VerticalAlignment.center] - point.y }
    }
}

/// A path in widget points, filling the widget.
private struct Drawn: Shape {
    let path: Path
    func path(in _: CGRect) -> Path { path }
}

private func dot(_ center: CGPoint, _ r: CGFloat) -> Path {
    Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r))
}

/// The two brass hairlines between the columns, a dot at each end.
private struct Dividers: View {
    let grid: PlateGrid

    var body: some View {
        let ends = [108, 236].flatMap { x in [grid.point(x, 22), grid.point(x, 136)] }
        var lines = Path()
        var dots = Path()
        for pair in stride(from: 0, to: ends.count, by: 2) {
            lines.move(to: ends[pair])
            lines.addLine(to: ends[pair + 1])
        }
        for end in ends { dots.addPath(dot(end, 1.3)) }
        return ZStack {
            Drawn(path: lines).stroke(brass.opacity(0.6), lineWidth: 0.6)
            Drawn(path: dots).fill(brass)
        }
    }
}

/// Now: the condition in a ticked brass dial, the temperature under it, and the day's range.
private struct TodayColumn: View {
    let forecast: Forecast
    let today: DayForecast
    let showsAge: Bool
    let grid: PlateGrid

    var body: some View {
        let cx = grid.x(57.5)
        let dial = grid.point(57.5, 50)
        ZStack(alignment: .topLeading) {
            Color.clear
            Drawn(path: dot(dial, 28)).stroke(brass, lineWidth: 0.8)
            Drawn(path: ticks(around: dial)).fill(brass.opacity(0.8))
            LineGlyph(symbolName: forecast.symbolName, ink: brass, scale: 2.1, lineWidth: 1.6, ember: true, fitting: 32)
                .center(on: dial)
            Text(TemperatureText.format(forecast.current))
                .font(.omen(34))
                .monospacedDigit()
                .foregroundStyle(Palette.bone)
                .place(x: cx, baseline: grid.y(showsAge ? 111 : 116), anchor: .center)
            summary
                .frame(maxWidth: grid.x(SummaryText.width))
                .place(x: cx, baseline: grid.y(showsAge ? 128 : 136), anchor: .center)
        }
    }

    /// "Clear · 39 to 58", a size smaller if it must. A condition too long for that ("Partly Cloudy")
    /// goes on a line of its own over the range, and the longest ("Scattered Thunderstorms") on two.
    /// Over the age line there's no room for a third line, so there the longest shrink instead.
    /// The condition is never cut short.
    @ViewBuilder private var summary: some View {
        let condition = forecast.conditionText
        let range = "\(bare(today.low)) to \(bare(today.high))"
        let line = { (size: CGFloat) in
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(condition).lineLimit(1).fixedSize()
                Text(" · \(range)").lineLimit(1).fixedSize()
            }
            .font(.omen(size))
        }
        ViewThatFits(in: .horizontal) {
            if showsAge {
                line(12).hanging(age, width: grid.x(94), drop: grid.y(13))
                line(11).hanging(age, width: grid.x(94), drop: grid.y(13))
                line(10).hanging(age, width: grid.x(94), drop: grid.y(13))
                Text(range).font(.omen(10)).lineLimit(1).fixedSize()
                    .hanging(shrinking(condition, size: 10), width: grid.x(SummaryText.width), drop: -10.5)
                    .hanging(age, width: grid.x(94), drop: 10.5)
                    .offset(y: 4.5)
            } else {
                line(12)
                line(11)
                line(10)
                stacked([condition, range], size: 11, pitch: 12, rise: 7).fixedSize()
                stacked(SummaryText.wrapped(condition) + [range], size: SummaryText.wrappedSize, pitch: 10, rise: 9)
            }
        }
        .monospacedDigit()
        .foregroundStyle(Palette.muted)
    }

    /// The quiet "as of" line under an old forecast.
    private var age: some View {
        shrinking("as of \(forecast.fetchedAt.formatted(.dateTime.weekday(.abbreviated).hour().minute()))", size: 9.5)
    }

    /// One line that shrinks when it is too wide, down to `SummaryText.floor` of its size.
    private func shrinking(_ text: String, size: CGFloat) -> some View {
        Text(text).font(.omen(size)).lineLimit(1).minimumScaleFactor(SummaryText.floor)
    }

    /// Lines set `pitch` apart, the first baseline `rise` above where a single line's would sit.
    private func stacked(_ lines: [String], size: CGFloat, pitch: CGFloat, rise: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(lines, id: \.self) { text in
                shrinking(text, size: size)
                    // Its own height, so only a line too wide shrinks; the frame sets the pitch.
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(height: pitch)
            }
        }
        .offset(y: -rise)
    }

    private func bare(_ fahrenheit: Double) -> String {
        TemperatureText.format(fahrenheit).replacingOccurrences(of: "°", with: "")
    }

    /// The dial's inner ring of short brass ticks, worn round like dots.
    private func ticks(around center: CGPoint) -> Path {
        var path = Path()
        for i in 0..<24 {
            let a = Double(i) * .pi / 12
            path.addPath(dot(CGPoint(x: center.x + 25 * CGFloat(cos(a)), y: center.y + 25 * CGFloat(sin(a))), 1.5))
        }
        return path
    }
}

/// How the line under the temperature fits a long condition.
enum SummaryText {
    /// The line's width on the plate's grid.
    static let width: CGFloat = 90
    /// The type size of a condition wrapped onto two lines.
    static let wrappedSize: CGFloat = 9
    /// The least a stacked line may shrink to, as a share of its size.
    static let floor: CGFloat = 0.65

    /// The condition as two lines, broken at its first space: "Scattered", "Thunderstorms".
    static func wrapped(_ condition: String) -> [String] {
        condition.split(separator: " ", maxSplits: 1).map(String.init)
    }
}

/// The next five days as a ruled table: day, glyph, low, high.
private struct DaysTable: View {
    let days: [DayForecast]
    let grid: PlateGrid

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            Drawn(path: rules(dots: false)).stroke(brass.opacity(0.45), lineWidth: 0.4)
            Drawn(path: rules(dots: true)).fill(brass.opacity(0.7))
            ForEach(Array(days.enumerated()), id: \.element.date) { index, day in
                let baseline = grid.y(40 + 24 * CGFloat(index))
                Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                    .foregroundStyle(Palette.bone)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: grid.x(31), alignment: .leading)
                    .place(x: grid.x(116), baseline: baseline)
                LineGlyph(symbolName: day.symbolName)
                    .center(on: CGPoint(x: grid.x(159), y: baseline - 4))
                Text(TemperatureText.format(day.low))
                    .foregroundStyle(Palette.verdigris)
                    .place(x: grid.x(196), baseline: baseline, anchor: .trailing)
                Text(TemperatureText.format(day.high))
                    .foregroundStyle(Palette.brass)
                    .place(x: grid.x(228), baseline: baseline, anchor: .trailing)
            }
            .font(.omen(14))
            .monospacedDigit()
        }
    }

    /// The hairlines between rows, or the dots at their left ends.
    private func rules(dots: Bool) -> Path {
        var path = Path()
        for index in 0..<max(days.count - 1, 0) {
            let y = grid.y(48 + 24 * CGFloat(index))
            if dots {
                path.addPath(dot(CGPoint(x: grid.x(114), y: y), 0.9))
            } else {
                path.move(to: CGPoint(x: grid.x(114), y: y))
                path.addLine(to: CGPoint(x: grid.x(230), y: y))
            }
        }
        return path
    }
}

/// The storm column: "Brewing" and a seal with the glyph of the next rain, snow or storm, pulled in from
/// above; "Breaking" and a dial counting it down once it has started; "All quiet" when the week is dry.
private struct StormColumn: View {
    let storm: Storm?
    let now: Date
    let grid: PlateGrid

    var body: some View {
        let (label, symbol, day, detail) = lines
        let cx = grid.x(285)
        let seal = grid.point(285, 82)
        ZStack(alignment: .topLeading) {
            Color.clear
            Text(label)
                .font(.eyebrow)
                .tracking(1.8)
                .textCase(.uppercase)
                .foregroundStyle(Palette.moonsilver)
                .lineLimit(1)
                // Tracking trails the last letter too; take it back so the word centers.
                .padding(.trailing, -1.8)
                .place(x: cx, baseline: grid.y(36), anchor: .center)
            if case .now(let until)? = storm?.when {
                StormDial(now: now, until: until, center: seal, radius: 26)
            } else {
                Drawn(path: dot(seal, 26)).stroke(brass, lineWidth: 0.8)
                Drawn(path: dot(seal, 22)).stroke(brass.opacity(0.6), style: StrokeStyle(lineWidth: 0.5, lineCap: .round, dash: [2, 3]))
                if storm != nil { PullIn(touch: CGPoint(x: seal.x, y: seal.y - 26)) }
                LineGlyph(symbolName: symbol, scale: 1.25)
                    .center(on: CGPoint(x: seal.x, y: seal.y - 1))
            }
            (Text(day).foregroundStyle(Palette.bone).font(.omen(14))
                + Text(detail.map { " · \($0)" } ?? "").foregroundStyle(Palette.muted).font(.omen(12)))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: grid.x(86))
                .place(x: cx, baseline: grid.y(132), anchor: .center)
        }
    }

    private var lines: (String, String, String, String?) {
        let hour = { (date: Date) in date.formatted(.dateTime.hour()) }
        let weekday = { (date: Date) in
            Calendar.current.isDate(date, inSameDayAs: now) ? "Today" : date.formatted(.dateTime.weekday(.abbreviated))
        }
        guard let storm else { return ("All quiet", "moon.stars", "Dry", "all week") }
        switch storm.when {
        case .now(let until): return ("Breaking", storm.symbolName, until.map { "till \(hour($0))" } ?? "Now", nil)
        case .at(let date): return ("Brewing", storm.symbolName, weekday(date), hour(date))
        case .on(let date): return ("Brewing", storm.symbolName, weekday(date), nil)
        }
    }
}

/// The small downward triangle that sits on the seal, pulling the storm in, with a node where it touches.
private struct PullIn: View {
    let touch: CGPoint

    var body: some View {
        var triangle = Path()
        triangle.move(to: touch)
        triangle.addLine(to: CGPoint(x: touch.x - 5, y: touch.y - 8))
        triangle.addLine(to: CGPoint(x: touch.x + 5, y: touch.y - 8))
        triangle.closeSubpath()
        return ZStack {
            Drawn(path: triangle).stroke(brass, style: StrokeStyle(lineWidth: 1, lineJoin: .round))
            Drawn(path: dot(touch, 1.3)).fill(brass)
        }
    }
}

/// A 12-hour clock face: hour ticks, the rest of the storm lit in verdigris from this hour to the
/// clearing hour, a node at the clearing hour, and the hours left in the middle.
private struct StormDial: View {
    let now: Date
    let until: Date?
    let center: CGPoint
    let radius: CGFloat

    var body: some View {
        let water = Palette.verdigris
        var ticks = Path()
        for hour in 0..<12 {
            let a = Double(hour) * .pi / 6
            ticks.move(to: point(a, radius - 1))
            ticks.addLine(to: point(a, radius - 4))
        }
        return ZStack(alignment: .topLeading) {
            Color.clear
            Drawn(path: dot(center, radius)).stroke(brass, lineWidth: 0.8)
            Drawn(path: ticks).stroke(brass.opacity(0.8), style: StrokeStyle(lineWidth: 0.8, lineCap: .round))
            Drawn(path: arc).stroke(water, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            if let until {
                Drawn(path: dot(point(angle(until), radius), 1.6)).fill(water)
            }
            Text(until.map(remaining) ?? "all day")
                .font(.omen(until == nil ? 11 : 17))
                .foregroundStyle(Palette.bone)
                .center(on: center)
        }
    }

    /// The point `r` from the center at `angle` radians clockwise from twelve.
    private func point(_ angle: Double, _ r: CGFloat) -> CGPoint {
        CGPoint(x: center.x + r * CGFloat(sin(angle)), y: center.y - r * CGFloat(cos(angle)))
    }

    /// The ring from now clockwise to `until`; the whole ring when `until` is nil or 12 hours or more away.
    private var arc: Path {
        let start = angle(now)
        var sweep = until.map { angle($0) - start } ?? 2 * .pi
        if sweep <= 0 { sweep += 2 * .pi }
        if let until, until.timeIntervalSince(now) >= 12 * 3600 { sweep = 2 * .pi }
        var path = Path()
        let steps = 72
        path.move(to: point(start, radius))
        for step in 1...steps { path.addLine(to: point(start + sweep * Double(step) / Double(steps), radius)) }
        return path
    }

    /// The hand's angle on a 12-hour face, in radians clockwise from the top.
    private func angle(_ date: Date) -> Double {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        let hours = Double(parts.hour! % 12) + Double(parts.minute!) / 60
        return hours * .pi / 6
    }

    /// "3h" or "40m" until `date`.
    private func remaining(_ date: Date) -> String {
        let minutes = date.timeIntervalSince(now) / 60
        return minutes < 60 ? "\(Int(minutes))m" : "\(Int((minutes / 60).rounded()))h"
    }
}

/// The plate's frame: a brass hairline inset 7 pt from the widget's edge, with a dot on it at each side,
/// 23 pt from the top and bottom.
public struct PlateFrame: View {
    public init() {}

    public var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let inset = CGRect(origin: .zero, size: size).insetBy(dx: 7, dy: 7)
            var dots = Path()
            for x in [inset.minX, inset.maxX] {
                for y in [23, size.height - 23] { dots.addPath(dot(CGPoint(x: x, y: y), 1.3)) }
            }
            return ZStack {
                Drawn(path: Path(roundedRect: inset, cornerRadius: Radius.widgetInset))
                    .stroke(brass.opacity(0.55), lineWidth: 0.6)
                Drawn(path: dots).fill(brass)
            }
        }
    }
}

public extension View {
    /// Draws the plate's frame behind this view, which should fill the widget, full bleed.
    func plateFrame() -> some View {
        background(PlateFrame())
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
            .font(.omen(14))
            .foregroundStyle(Palette.muted)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
