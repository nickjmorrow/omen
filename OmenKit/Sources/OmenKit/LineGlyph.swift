import SwiftUI

/// A weather glyph engraved in line work, for the widget's plate: strokes in one ink, rain and snow in
/// verdigris, and parts hidden behind a cloud masked with the ground color. Drawn at `scale` times a
/// 16 pt design (1 is a forecast row; about 2 fills the big dial), centered on its visible ink.
public struct LineGlyph: View {
    let symbolName: String
    let ink: Color
    let scale: CGFloat
    let lineWidth: CGFloat
    let ember: Bool
    let fitting: CGFloat?

    /// `ember` puts the ember dot in a clear sun's center. `fitting` caps the ink's longer side, in points,
    /// so a tall glyph (a cloud with rain under it) draws smaller than a sun at the same scale.
    public init(symbolName: String, ink: Color = Palette.bone.color, scale: CGFloat = 1, lineWidth: CGFloat = 1.1,
                ember: Bool = false, fitting: CGFloat? = nil) {
        self.symbolName = symbolName
        self.ink = ink
        self.scale = scale
        self.lineWidth = lineWidth
        self.ember = ember
        self.fitting = fitting
    }

    public var body: some View {
        let size = 18 * scale
        if let glyph = WeatherGlyph(symbolName: symbolName) {
            let layers = LineArt.layers(glyph, ember: ember)
            let box = layers.reduce(CGRect.null) { $0.union($1.path.boundingRect) }
            let scale = fitting.map { min(self.scale, $0 / max(box.width, box.height)) } ?? self.scale
            let transform = CGAffineTransform(scaleX: scale, y: scale).translatedBy(x: -box.midX, y: -box.midY)
            ZStack {
                ForEach(layers.indices, id: \.self) { index in
                    let layer = layers[index]
                    let path = CenteredPath(path: layer.path.applying(transform))
                    switch layer.kind {
                    case .stroke(let tint):
                        path.stroke(color(tint), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                    case .mask:
                        path.fill(Palette.ink.color)
                    case .dot(let tint):
                        path.fill(color(tint))
                    }
                }
            }
            .frame(width: size, height: size)
        } else {
            // Rare conditions (tornado, hurricane…) keep Apple's symbol, in the same ink.
            Image(systemName: symbolName)
                .resizable()
                .scaledToFit()
                .fontWeight(.light)
                .foregroundStyle(ink)
                .frame(width: 15 * scale, height: 15 * scale)
                .frame(width: size, height: size)
        }
    }

    private func color(_ tint: LineArt.Tint) -> Color {
        switch tint {
        case .ink: ink
        case .water: Palette.verdigris.color
        case .brass: Palette.brass.color
        case .ember: Palette.ember.color
        }
    }
}

/// A path drawn around the center of its frame.
private struct CenteredPath: Shape {
    let path: Path
    func path(in rect: CGRect) -> Path { path.offsetBy(dx: rect.midX, dy: rect.midY) }
}

/// The glyphs' geometry, in points at scale 1 around the origin.
enum LineArt {
    enum Tint { case ink, water, brass, ember }
    enum Kind { case stroke(Tint), mask, dot(Tint) }
    struct Layer {
        let path: Path
        let kind: Kind
    }

    static func layers(_ glyph: WeatherGlyph, ember: Bool) -> [Layer] {
        switch glyph {
        case .clear:
            var layers = [Layer(path: sun(at: .zero, k: 1), kind: .stroke(.ink))]
            if ember { layers.append(Layer(path: circle(.zero, 0.95), kind: .dot(.ember))) }
            return layers
        case .clearNight:
            return [Layer(path: moon(at: .zero, r: 6), kind: .stroke(.ink))]
        case .partlyCloudy:
            return behindCloud(sun(at: CGPoint(x: -3, y: -3.4), k: 0.68))
        case .partlyCloudyNight:
            return behindCloud(moon(at: CGPoint(x: -3, y: -3.2), r: 4.2))
        case .cloudy:
            return [Layer(path: cloud(dx: 0, dy: 0, k: 1.1), kind: .stroke(.ink))]
        case .fog:
            return [
                Layer(path: cloud(dx: 0, dy: -1, k: 1), kind: .stroke(.ink)),
                Layer(path: lines([(-6.5, 5.5, 6.5, 5.5), (-4.5, 8.5, 5, 8.5)]), kind: .stroke(.ink)),
            ]
        case .haze:
            return [
                Layer(path: sun(at: CGPoint(x: 0, y: -2), k: 0.72), kind: .stroke(.ink)),
                Layer(path: lines([(-7, 5.5, 7, 5.5), (-5, 8.5, 5, 8.5)]), kind: .stroke(.ink)),
            ]
        case .windy:
            return [Layer(path: wind(), kind: .stroke(.ink))]
        case .drizzle:
            return rain(lines([(-3, 6.5, -3.3, 7.4), (0.5, 7.5, 0.2, 8.4), (4, 6.5, 3.7, 7.4)]))
        case .rain:
            return rain(lines([(-3, 6, -4, 9), (0.5, 6, -0.5, 9), (4, 6, 3, 9)]))
        case .heavyRain:
            return rain(lines([(-3.5, 5.5, -4.8, 10), (-0.5, 5.5, -1.8, 10), (2.5, 5.5, 1.2, 10), (5.5, 5.5, 4.2, 10)]))
        case .sunShowers:
            return behindCloud(sun(at: CGPoint(x: -3, y: -3.4), k: 0.68))
                + [Layer(path: lines([(-1.5, 6, -2.5, 9), (2, 6, 1, 9), (5.5, 6, 4.5, 9)]), kind: .stroke(.water))]
        case .thunderstorms:
            var bolt = Path()
            bolt.move(to: CGPoint(x: 1.2, y: 4.5))
            bolt.addLine(to: CGPoint(x: -1.2, y: 7.8))
            bolt.addLine(to: CGPoint(x: 1.0, y: 7.8))
            bolt.addLine(to: CGPoint(x: -1.0, y: 11))
            return [Layer(path: cloud(dx: 0, dy: 0, k: 1), kind: .stroke(.ink)), Layer(path: bolt, kind: .stroke(.brass)),
                    Layer(path: lines([(-3.5, 6, -4.3, 8.5), (4.5, 6, 3.7, 8.5)]), kind: .stroke(.water))]
        case .snow:
            var flakes = Path()
            for center in [CGPoint(x: -3, y: 7), CGPoint(x: 1, y: 8.8), CGPoint(x: 4.8, y: 6.8)] {
                flakes.addPath(asterisk(at: center, r: 1.3))
            }
            return [Layer(path: cloud(dx: 0, dy: 0, k: 1), kind: .stroke(.ink)), Layer(path: flakes, kind: .stroke(.water))]
        case .flurries:
            return [Layer(path: snowflake(r: 7), kind: .stroke(.ink))]
        case .sleet:
            var dots = Path()
            dots.addPath(circle(CGPoint(x: 0.4, y: 8), 0.9))
            return [Layer(path: cloud(dx: 0, dy: 0, k: 1), kind: .stroke(.ink)),
                    Layer(path: lines([(-3, 6, -4, 9), (4, 6, 3, 9)]), kind: .stroke(.water)),
                    Layer(path: dots, kind: .dot(.water))]
        case .hail:
            var stones = Path()
            for center in [CGPoint(x: -3.2, y: 7), CGPoint(x: 0.6, y: 8.8), CGPoint(x: 4.2, y: 7)] {
                stones.addPath(circle(center, 1))
            }
            return [Layer(path: cloud(dx: 0, dy: 0, k: 1), kind: .stroke(.ink)), Layer(path: stones, kind: .stroke(.water))]
        }
    }

    /// A rain cloud: the cloud over `drops` in verdigris.
    private static func rain(_ drops: Path) -> [Layer] {
        [Layer(path: cloud(dx: 0, dy: 0, k: 1), kind: .stroke(.ink)), Layer(path: drops, kind: .stroke(.water))]
    }

    /// `body` with a cloud in front of it, lower right, masking what it covers.
    private static func behindCloud(_ body: Path) -> [Layer] {
        let front = cloud(dx: 1.6, dy: 2.2, k: 1)
        return [Layer(path: body, kind: .stroke(.ink)), Layer(path: front, kind: .mask), Layer(path: front, kind: .stroke(.ink))]
    }

    /// The mockup's cloud: a flat base and three lobes, rising from y = 3 to about -7.6.
    static func cloud(dx: CGFloat, dy: CGFloat, k: CGFloat) -> Path {
        let p = { (x: CGFloat, y: CGFloat) in CGPoint(x: x * k + dx, y: y * k + dy) }
        var path = Path()
        path.move(to: p(-6, 3))
        path.addLine(to: p(5, 3))
        svgArc(&path, from: p(5, 3), to: p(5, -3.4), radius: 3.2 * k, sweep: false)
        svgArc(&path, from: p(5, -3.4), to: p(-3.5, -2.2), radius: 4.6 * k, sweep: false)
        svgArc(&path, from: p(-3.5, -2.2), to: p(-6, 3), radius: 2.7 * k, sweep: false)
        path.closeSubpath()
        return path
    }

    /// A sun: a core and eight rays.
    static func sun(at c: CGPoint, k: CGFloat) -> Path {
        var path = circle(c, 3.4 * k)
        for i in 0..<8 {
            let a = Double(i) * .pi / 4
            let (dx, dy) = (CGFloat(cos(a)), CGFloat(sin(a)))
            path.move(to: CGPoint(x: c.x + dx * 5.9 * k, y: c.y + dy * 5.9 * k))
            path.addLine(to: CGPoint(x: c.x + dx * 7.5 * k, y: c.y + dy * 7.5 * k))
        }
        return path
    }

    /// A crescent opening to the upper right.
    static func moon(at c: CGPoint, r: CGFloat) -> Path {
        let disc = circle(c, r)
        let bite = circle(CGPoint(x: c.x + r * 0.55, y: c.y - r * 0.45), r * 0.82)
        return disc.subtracting(bite)
    }

    static func circle(_ c: CGPoint, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    }

    private static func lines(_ segments: [(CGFloat, CGFloat, CGFloat, CGFloat)]) -> Path {
        var path = Path()
        for (x1, y1, x2, y2) in segments {
            path.move(to: CGPoint(x: x1, y: y1))
            path.addLine(to: CGPoint(x: x2, y: y2))
        }
        return path
    }

    private static func asterisk(at c: CGPoint, r: CGFloat) -> Path {
        var path = Path()
        for i in 0..<3 {
            let a = Double(i) * .pi / 3 + .pi / 2
            let (dx, dy) = (CGFloat(cos(a)) * r, CGFloat(sin(a)) * r)
            path.move(to: CGPoint(x: c.x - dx, y: c.y - dy))
            path.addLine(to: CGPoint(x: c.x + dx, y: c.y + dy))
        }
        return path
    }

    private static func snowflake(r: CGFloat) -> Path {
        var path = asterisk(at: .zero, r: r)
        for i in 0..<6 {
            let a = Double(i) * .pi / 3 + .pi / 2
            let along = CGPoint(x: CGFloat(cos(a)) * r * 0.62, y: CGFloat(sin(a)) * r * 0.62)
            for side in [-1.0, 1.0] {
                let b = a + side * .pi / 4
                path.move(to: along)
                path.addLine(to: CGPoint(x: along.x + CGFloat(cos(b)) * r * 0.3, y: along.y + CGFloat(sin(b)) * r * 0.3))
            }
        }
        return path
    }

    /// Three gusts, the upper two curling back at their ends.
    private static func wind() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: -7.5, y: -1.5))
        path.addLine(to: CGPoint(x: 2.5, y: -1.5))
        svgArc(&path, from: CGPoint(x: 2.5, y: -1.5), to: CGPoint(x: 2.5, y: -6.1), radius: 2.3, sweep: false, large: true)
        path.move(to: CGPoint(x: -7.5, y: 2))
        path.addLine(to: CGPoint(x: 5, y: 2))
        svgArc(&path, from: CGPoint(x: 5, y: 2), to: CGPoint(x: 5, y: 6.6), radius: 2.3, sweep: true, large: true)
        path.move(to: CGPoint(x: -5.5, y: 5.5))
        path.addLine(to: CGPoint(x: 0.5, y: 5.5))
        return path
    }

    /// SVG's circular arc command (`A r r 0 large sweep x y`), sampled into short segments.
    /// `sweep` true turns clockwise on screen. A radius too short for the chord grows to fit, as in SVG.
    static func svgArc(_ path: inout Path, from p1: CGPoint, to p2: CGPoint, radius: CGFloat, sweep: Bool, large: Bool = false) {
        let mid = CGPoint(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2)
        let half = CGPoint(x: (p1.x - p2.x) / 2, y: (p1.y - p2.y) / 2)
        let halfLength = (half.x * half.x + half.y * half.y).squareRoot()
        guard halfLength > 0 else { return }
        let r = max(radius, halfLength)
        let h = max(r * r - halfLength * halfLength, 0).squareRoot()
        let sign: CGFloat = large != sweep ? 1 : -1
        let center = CGPoint(x: mid.x + sign * h * half.y / halfLength, y: mid.y - sign * h * half.x / halfLength)
        let a1 = atan2(Double(p1.y - center.y), Double(p1.x - center.x))
        var delta = atan2(Double(p2.y - center.y), Double(p2.x - center.x)) - a1
        if sweep, delta < 0 { delta += 2 * .pi }
        if !sweep, delta > 0 { delta -= 2 * .pi }
        let steps = 24
        for step in 1...steps {
            let a = a1 + delta * Double(step) / Double(steps)
            path.addLine(to: CGPoint(x: center.x + r * CGFloat(cos(a)), y: center.y + r * CGFloat(sin(a))))
        }
    }
}
