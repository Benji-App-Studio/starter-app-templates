import SwiftUI

/// The part of a cup that holds the drink, in a unit box. `CupAccessory` adds handles, lids and stems.
nonisolated struct CupBody: Shape {
    let style: CupStyle

    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.minY + y * h) }
        var path = Path()
        switch style {
        case .glass:
            taper(&path, top: (0.1, 0.9), bottom: (0.2, 0.8), y: (0.04, 1), radius: 0.08 * w, p: p)
        case .tall:
            taper(&path, top: (0.2, 0.8), bottom: (0.26, 0.74), y: (0.02, 1), radius: 0.07 * w, p: p)
        case .mug:
            taper(&path, top: (0.08, 0.76), bottom: (0.1, 0.74), y: (0.14, 1), radius: 0.12 * w, p: p)
        case .teacup:
            path.move(to: p(0.04, 0.3))
            path.addLine(to: p(0.8, 0.3))
            path.addCurve(to: p(0.42, 0.9), control1: p(0.8, 0.7), control2: p(0.62, 0.9))
            path.addCurve(to: p(0.04, 0.3), control1: p(0.22, 0.9), control2: p(0.04, 0.7))
            path.closeSubpath()
        case .takeaway:
            taper(&path, top: (0.12, 0.88), bottom: (0.24, 0.76), y: (0.16, 1), radius: 0.06 * w, p: p)
        case .bottle:
            path.move(to: p(0.38, 0.06))
            path.addLine(to: p(0.62, 0.06))
            path.addLine(to: p(0.62, 0.16))
            path.addCurve(to: p(0.82, 0.34), control1: p(0.62, 0.22), control2: p(0.82, 0.24))
            path.addLine(to: p(0.82, 0.92))
            path.addQuadCurve(to: p(0.74, 1), control: p(0.82, 1))
            path.addLine(to: p(0.26, 1))
            path.addQuadCurve(to: p(0.18, 0.92), control: p(0.18, 1))
            path.addLine(to: p(0.18, 0.34))
            path.addCurve(to: p(0.38, 0.16), control1: p(0.18, 0.24), control2: p(0.38, 0.22))
            path.closeSubpath()
        case .can:
            path.addRoundedRect(in: CGRect(origin: p(0.2, 0.08), size: CGSize(width: 0.6 * w, height: 0.92 * h)),
                                cornerSize: CGSize(width: 0.1 * w, height: 0.08 * w))
        case .stemmed:
            path.move(to: p(0.16, 0.06))
            path.addLine(to: p(0.84, 0.06))
            path.addCurve(to: p(0.5, 0.6), control1: p(0.86, 0.42), control2: p(0.72, 0.6))
            path.addCurve(to: p(0.16, 0.06), control1: p(0.28, 0.6), control2: p(0.14, 0.42))
            path.closeSubpath()
        }
        return path
    }

    private func taper(_ path: inout Path, top: (CGFloat, CGFloat), bottom: (CGFloat, CGFloat), y: (CGFloat, CGFloat),
                       radius: CGFloat, p: (CGFloat, CGFloat) -> CGPoint) {
        let bl = p(bottom.0, y.1), br = p(bottom.1, y.1)
        path.move(to: p(top.0, y.0))
        path.addLine(to: p(top.1, y.0))
        path.addLine(to: CGPoint(x: br.x + radius * 0.15, y: br.y - radius))
        path.addQuadCurve(to: CGPoint(x: br.x - radius, y: br.y), control: br)
        path.addLine(to: CGPoint(x: bl.x + radius, y: bl.y))
        path.addQuadCurve(to: CGPoint(x: bl.x - radius * 0.15, y: bl.y - radius), control: bl)
        path.closeSubpath()
    }
}
