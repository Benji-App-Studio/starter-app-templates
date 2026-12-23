import CoreGraphics
import Foundation

/// Draws one stroke of one brush into a context, a segment at a time. Every brush is built from
/// plain Core Graphics marks: a smoothed line, soft round dabs, or scattered dots.
struct StrokePainter {
    let kind: BrushKind
    let paint: Paint
    /// Brush width in page pixels.
    let width: CGFloat

    private var last: CGPoint
    private var lastMid: CGPoint
    private var carry: CGFloat = 0
    private var jitter: Jitter
    private let soft: CGGradient?
    private let shades: [CGColor]

    init(kind: BrushKind, paint: Paint, width: CGFloat, start: CGPoint) {
        self.kind = kind
        self.paint = paint
        self.width = width
        last = start
        lastMid = start
        jitter = Jitter(seed: UInt64(abs(start.x * 7919 + start.y * 104_729)) &+ UInt64(paint.hex))
        let softAlpha: CGFloat = switch kind {
        case .watercolor: 0.26
        case .airbrush: 0.14
        case .neon: 0.16
        default: 0
        }
        if softAlpha > 0 {
            let colors = [paint.cgColor.copy(alpha: softAlpha), paint.cgColor.copy(alpha: 0)].compactMap { $0 }
            soft = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1])
        } else {
            soft = nil
        }
        shades = [
            paint.cgColor,
            paint.mixed(with: .white, amount: 0.45).cgColor,
            paint.mixed(with: .white, amount: 0.8).cgColor,
            paint.mixed(with: Paint(hex: 0x000000), amount: 0.25).cgColor,
        ]
    }

    private var radius: CGFloat { width / 2 }

    /// How far past the finger the brush can leave a mark.
    var reach: CGFloat {
        switch kind {
        case .marker, .pencil, .halftone, .glitter: radius + 2
        case .watercolor: radius * 1.1 + 2
        case .airbrush: radius * 1.6 + 2
        case .neon: radius * 1.4 + 2
        case .spray: radius * 1.3 + 4
        }
    }

    /// The first touch: a single dab. Returns the box it marked.
    mutating func begin(in context: CGContext) -> CGRect {
        switch kind {
        case .marker:
            context.setFillColor(paint.cgColor)
            context.fillEllipse(in: CGRect(x: last.x - radius, y: last.y - radius, width: width, height: width))
        default:
            stamp(at: last, in: context)
            if kind == .neon { core(from: last, control: last, to: last, in: context) }
        }
        return box(around: last, last)
    }

    /// The finger moved. Returns the box the new segment marked.
    mutating func move(to point: CGPoint, in context: CGContext) -> CGRect {
        let from = last
        let mid = CGPoint(x: (from.x + point.x) / 2, y: (from.y + point.y) / 2)
        switch kind {
        case .marker:
            context.setStrokeColor(paint.cgColor)
            context.setLineWidth(width)
            context.move(to: lastMid)
            context.addQuadCurve(to: mid, control: from)
            context.strokePath()
        default:
            stamps(from: from, to: point, in: context)
            if kind == .neon { core(from: lastMid, control: from, to: mid, in: context) }
        }
        let dirty = box(around: lastMid, from).union(box(around: mid, point))
        last = point
        lastMid = mid
        return dirty
    }

    /// The finger lifted: joins the last smoothed point to where the finger stopped.
    mutating func finish(in context: CGContext) -> CGRect {
        switch kind {
        case .marker:
            context.setStrokeColor(paint.cgColor)
            context.setLineWidth(width)
            context.move(to: lastMid)
            context.addLine(to: last)
            context.strokePath()
        case .neon:
            core(from: lastMid, control: last, to: last, in: context)
        default:
            break
        }
        return box(around: lastMid, last)
    }

    private func box(around a: CGPoint, _ b: CGPoint) -> CGRect {
        CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y))
            .insetBy(dx: -reach, dy: -reach)
    }

    private var spacing: CGFloat {
        switch kind {
        case .pencil: 1.5
        case .watercolor: max(1.5, radius * 0.25)
        case .airbrush, .neon: max(1.5, radius * 0.3)
        case .glitter: max(2, radius * 0.35)
        case .halftone: max(2, radius * 0.5)
        case .spray: max(2, radius * 0.4)
        case .marker: 1
        }
    }

    private mutating func stamps(from: CGPoint, to: CGPoint, in context: CGContext) {
        let dx = to.x - from.x
        let dy = to.y - from.y
        let length = (dx * dx + dy * dy).squareRoot()
        guard length > 0 else { return }
        let step = spacing
        var travelled = step - carry
        while travelled <= length {
            let t = travelled / length
            stamp(at: CGPoint(x: from.x + dx * t, y: from.y + dy * t), in: context)
            travelled += step
        }
        carry = length - (travelled - step)
    }

    private mutating func stamp(at center: CGPoint, in context: CGContext) {
        switch kind {
        case .marker:
            break
        case .pencil:
            context.setFillColor(paint.cgColor.copy(alpha: 0.6) ?? paint.cgColor)
            for _ in 0..<3 {
                dot(at: jitter.point(around: center, radius: radius), size: 0.7 + jitter.unit() * 0.7, in: context)
            }
        case .watercolor:
            softDab(at: center, radius: radius * 1.1, in: context)
        case .airbrush:
            softDab(at: center, radius: radius * 1.6, in: context)
        case .neon:
            softDab(at: center, radius: radius * 1.4, in: context)
        case .glitter:
            let count = max(4, Int(radius * 0.9))
            for _ in 0..<count {
                context.setFillColor(shades[Int(jitter.unit() * CGFloat(shades.count)) % shades.count])
                dot(at: jitter.point(around: center, radius: radius), size: 1.2 + jitter.unit() * 2, in: context)
            }
        case .halftone:
            let grid = max(8, width * 0.22)
            context.setFillColor(paint.cgColor)
            let minColumn = Int(((center.x - radius) / grid).rounded(.down))
            let maxColumn = Int(((center.x + radius) / grid).rounded(.up))
            let minRow = Int(((center.y - radius) / grid).rounded(.down))
            let maxRow = Int(((center.y + radius) / grid).rounded(.up))
            for row in minRow...maxRow {
                for column in minColumn...maxColumn {
                    // Every other row is shifted half a cell, the way print screens are.
                    let x = (CGFloat(column) + (row.isMultiple(of: 2) ? 0 : 0.5)) * grid
                    let y = CGFloat(row) * grid
                    let distance = ((x - center.x) * (x - center.x) + (y - center.y) * (y - center.y)).squareRoot()
                    guard distance < radius else { continue }
                    dot(at: CGPoint(x: x, y: y), size: grid * 0.44 * (1 - distance / radius * 0.7), in: context)
                }
            }
        case .spray:
            let count = max(3, Int(radius * 0.35))
            context.setFillColor(paint.cgColor.copy(alpha: 0.85) ?? paint.cgColor)
            for _ in 0..<count {
                dot(at: jitter.point(around: center, radius: radius * 1.3), size: 0.8 + jitter.unit() * 1.6, in: context)
            }
        }
    }

    private func dot(at point: CGPoint, size: CGFloat, in context: CGContext) {
        context.fillEllipse(in: CGRect(x: point.x - size, y: point.y - size, width: size * 2, height: size * 2))
    }

    private func softDab(at center: CGPoint, radius: CGFloat, in context: CGContext) {
        guard let soft else { return }
        context.drawRadialGradient(soft, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
    }

    /// Neon's bright centre line.
    private func core(from: CGPoint, control: CGPoint, to: CGPoint, in context: CGContext) {
        context.setStrokeColor(paint.mixed(with: .white, amount: 0.72).cgColor)
        context.setLineWidth(max(2, width * 0.26))
        context.move(to: from)
        context.addQuadCurve(to: to, control: control)
        context.strokePath()
    }
}
