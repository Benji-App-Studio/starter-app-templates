import SwiftUI

/// The printed paper on the folds of the concertina. Each kind of breath has its own.
enum BellowsPaper: Int, CaseIterable {
    case waves, stars, rays, diamonds, leaves, halves

    var ground: Color {
        switch self {
        case .waves: Color(rgb: 0x2E7478)
        case .stars: Color(rgb: 0x2B3B6E)
        case .rays: Color(rgb: 0xE0A036)
        case .diamonds: Color(rgb: 0xA63A2B)
        case .leaves: Color(rgb: 0x5C8A5F)
        case .halves: Color(rgb: 0xE6DAC0)
        }
    }

    var print: Color {
        switch self {
        case .waves: Color(rgb: 0xEFE3C6)
        case .stars: Color(rgb: 0xEBC66E)
        case .rays: Color(rgb: 0x9C3325)
        case .diamonds: Color(rgb: 0xF2DFC0)
        case .leaves: Color(rgb: 0xEFEACF)
        case .halves: Color(rgb: 0x2E5247)
        }
    }

    /// The print on one panel, in a 1 by 1 square. `index` is the panel's place along the bellows, so
    /// waves and rays run on from fold to fold.
    func motif(_ index: Int) -> Path {
        let even = index.isMultiple(of: 2)
        return Path { path in
            switch self {
            case .waves:
                for row in 0..<4 {
                    let y = 0.14 + Double(row) * 0.24
                    let from = even ? y - 0.045 : y + 0.045, to = even ? y + 0.045 : y - 0.045
                    path.move(to: CGPoint(x: 0, y: from))
                    path.addCurve(to: CGPoint(x: 1, y: to), control1: CGPoint(x: 0.5, y: from), control2: CGPoint(x: 0.5, y: to))
                    path.addLine(to: CGPoint(x: 1, y: to + 0.045))
                    path.addCurve(to: CGPoint(x: 0, y: from + 0.045), control1: CGPoint(x: 0.5, y: to + 0.045),
                                  control2: CGPoint(x: 0.5, y: from + 0.045))
                    path.closeSubpath()
                }
            case .stars:
                star(in: &path, at: CGPoint(x: 0.5, y: even ? 0.3 : 0.66), radius: 0.3)
                path.addEllipse(in: CGRect(x: 0.36, y: even ? 0.66 : 0.16, width: 0.28, height: 0.07))
                path.addEllipse(in: CGRect(x: 0.4, y: even ? 0.86 : 0.9, width: 0.2, height: 0.05))
            case .rays:
                for step in 0..<5 {
                    let y = 0.02 + Double(step) * 0.2
                    path.move(to: CGPoint(x: even ? 0 : 1, y: y + 0.06))
                    path.addLine(to: CGPoint(x: even ? 1 : 0, y: y))
                    path.addLine(to: CGPoint(x: even ? 1 : 0, y: y + 0.12))
                    path.closeSubpath()
                }
            case .diamonds:
                for row in 0..<3 {
                    let y = 0.18 + Double(row) * 0.32
                    path.move(to: CGPoint(x: 0.5, y: y - 0.13))
                    path.addLine(to: CGPoint(x: 0.94, y: y))
                    path.addLine(to: CGPoint(x: 0.5, y: y + 0.13))
                    path.addLine(to: CGPoint(x: 0.06, y: y))
                    path.closeSubpath()
                }
            case .leaves:
                for row in 0..<3 {
                    let y = 0.18 + Double(row) * 0.32
                    let from = CGPoint(x: even ? 0.06 : 0.94, y: y + 0.11), to = CGPoint(x: even ? 0.94 : 0.06, y: y - 0.11)
                    path.move(to: from)
                    path.addQuadCurve(to: to, control: CGPoint(x: even ? 0.15 : 0.85, y: y - 0.13))
                    path.addQuadCurve(to: from, control: CGPoint(x: even ? 0.85 : 0.15, y: y + 0.13))
                    path.closeSubpath()
                }
            case .halves:
                for row in 0..<3 {
                    let y = 0.18 + Double(row) * 0.32
                    path.move(to: CGPoint(x: even ? 1 : 0, y: y - 0.13))
                    path.addQuadCurve(to: CGPoint(x: even ? 1 : 0, y: y + 0.13), control: CGPoint(x: even ? -0.6 : 1.6, y: y))
                    path.closeSubpath()
                }
            }
        }
    }

    private func star(in path: inout Path, at center: CGPoint, radius: Double) {
        for point in 0..<10 {
            let angle = Double(point) * .pi / 5 - .pi / 2
            let length = point.isMultiple(of: 2) ? radius : radius * 0.42
            let spot = CGPoint(x: center.x + cos(angle) * length * 1.3, y: center.y + sin(angle) * length * 0.8)
            if point == 0 { path.move(to: spot) } else { path.addLine(to: spot) }
        }
        path.closeSubpath()
    }
}
