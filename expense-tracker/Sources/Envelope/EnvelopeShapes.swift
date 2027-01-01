import SwiftUI

/// The front of an envelope: straight sides and a soft V cut into the top edge, where the notes go in.
nonisolated struct PocketShape: Shape {
    /// How deep the V goes, as a part of the height.
    var depth: CGFloat = 0.34
    var corner: CGFloat = 0.05

    func path(in rect: CGRect) -> Path {
        let radius = rect.width * corner
        let tip = CGPoint(x: rect.midX, y: rect.minY + rect.height * depth)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: tip.x - rect.width * 0.07, y: tip.y - rect.height * depth * 0.14))
        path.addQuadCurve(to: CGPoint(x: tip.x + rect.width * 0.07, y: tip.y - rect.height * depth * 0.14),
                          control: CGPoint(x: tip.x, y: tip.y))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - radius, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - radius), control: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// The flap, standing up from the top edge. Turned over, the same shape closes the envelope.
nonisolated struct FlapShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.09, y: rect.minY + rect.height * 0.13))
        path.addQuadCurve(to: CGPoint(x: rect.midX + rect.width * 0.09, y: rect.minY + rect.height * 0.13),
                          control: CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.04))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// The two creases that run from the bottom corners up to the V.
nonisolated struct CreaseShape: Shape {
    var depth: CGFloat = 0.34

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let tip = CGPoint(x: rect.midX, y: rect.minY + rect.height * depth)
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.03, y: rect.maxY - rect.height * 0.03))
        path.addLine(to: CGPoint(x: tip.x - rect.width * 0.05, y: tip.y + rect.height * 0.03))
        path.move(to: CGPoint(x: rect.maxX - rect.width * 0.03, y: rect.maxY - rect.height * 0.03))
        path.addLine(to: CGPoint(x: tip.x + rect.width * 0.05, y: tip.y + rect.height * 0.03))
        return path
    }
}

/// Fine diagonal lines, like the printed lining of an envelope.
nonisolated struct HatchShape: Shape {
    var gap: CGFloat = 5

    func path(in rect: CGRect) -> Path {
        var path = Path()
        var x = rect.minX - rect.height
        while x < rect.maxX {
            path.move(to: CGPoint(x: x, y: rect.maxY))
            path.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            x += gap
        }
        return path
    }
}
