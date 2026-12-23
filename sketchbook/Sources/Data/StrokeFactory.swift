import PencilKit

/// Builds ink in code: demo strokes for the how-to journal, workbook guides and sample data.
/// Nothing here is a bundled image.
enum StrokeFactory {
    static func stroke(_ points: [CGPoint], ink: PKInkingTool.InkType = .pen, color: UInt32, width: CGFloat = 4) -> PKStroke {
        let strokePoints = points.enumerated().map { offset, point in
            PKStrokePoint(
                location: point,
                timeOffset: TimeInterval(offset) * 0.01,
                size: CGSize(width: width, height: width),
                opacity: 1,
                force: 1,
                azimuth: 0,
                altitude: .pi / 2
            )
        }
        let path = PKStrokePath(controlPoints: strokePoints, creationDate: .now)
        return PKStroke(ink: PKInk(ink, color: UIColor(rgb: color)), path: path)
    }

    static func circle(center: CGPoint, radius: CGFloat, steps: Int = 48) -> [CGPoint] {
        (0...steps).map { step in
            let angle = CGFloat(step) / CGFloat(steps) * 2 * .pi
            return CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
        }
    }

    static func line(from start: CGPoint, to end: CGPoint, steps: Int = 16) -> [CGPoint] {
        (0...steps).map { step in
            let t = CGFloat(step) / CGFloat(steps)
            return CGPoint(x: start.x + (end.x - start.x) * t, y: start.y + (end.y - start.y) * t)
        }
    }

    static func wave(from start: CGPoint, length: CGFloat, amplitude: CGFloat, waves: CGFloat = 3) -> [CGPoint] {
        (0...60).map { step in
            let t = CGFloat(step) / 60
            return CGPoint(x: start.x + length * t, y: start.y + sin(t * waves * 2 * .pi) * amplitude)
        }
    }

    static func spiral(center: CGPoint, turns: CGFloat, spacing: CGFloat) -> [CGPoint] {
        let steps = Int(turns * 40)
        return (0...steps).map { step in
            let angle = CGFloat(step) / 40 * 2 * .pi
            let radius = spacing * angle / (2 * .pi)
            return CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
        }
    }

    /// A five-petal flower with a stem.
    static func flower(at center: CGPoint, size: CGFloat, petal: UInt32, stem: UInt32) -> [PKStroke] {
        var strokes: [PKStroke] = []
        for index in 0..<5 {
            let angle = CGFloat(index) / 5 * 2 * .pi - .pi / 2
            let petalCenter = CGPoint(x: center.x + cos(angle) * size * 0.45, y: center.y + sin(angle) * size * 0.45)
            strokes.append(stroke(circle(center: petalCenter, radius: size * 0.32), ink: .watercolor, color: petal, width: 14))
        }
        strokes.append(stroke(circle(center: center, radius: size * 0.16), ink: .crayon, color: 0xE8A030, width: 10))
        strokes.append(stroke(line(from: CGPoint(x: center.x, y: center.y + size * 0.6), to: CGPoint(x: center.x - size * 0.1, y: center.y + size * 2.2)), ink: .pencil, color: stem, width: 6))
        return strokes
    }

    /// Box with a label line: used by the "think with your hands" diagrams.
    static func box(_ rect: CGRect, color: UInt32) -> PKStroke {
        stroke([
            CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY),
            CGPoint(x: rect.minX, y: rect.minY),
        ], ink: .monoline, color: color, width: 4)
    }

    static func arrow(from start: CGPoint, to end: CGPoint, color: UInt32) -> [PKStroke] {
        let angle = atan2(end.y - start.y, end.x - start.x)
        let head: CGFloat = 18
        let left = CGPoint(x: end.x - cos(angle - 0.5) * head, y: end.y - sin(angle - 0.5) * head)
        let right = CGPoint(x: end.x - cos(angle + 0.5) * head, y: end.y - sin(angle + 0.5) * head)
        return [
            stroke(line(from: start, to: end), ink: .monoline, color: color, width: 4),
            stroke([left, end, right], ink: .monoline, color: color, width: 4),
        ]
    }
}
