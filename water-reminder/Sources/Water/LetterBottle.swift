import SwiftUI

/// A small bottle with a rolled letter in it, drawn around its own middle.
struct LetterBottle {
    func paint(_ context: GraphicsContext) {
        let glass = Path { path in
            path.move(to: CGPoint(x: -6, y: -34))
            path.addLine(to: CGPoint(x: 6, y: -34))
            path.addLine(to: CGPoint(x: 6, y: -20))
            path.addCurve(to: CGPoint(x: 15, y: -4), control1: CGPoint(x: 6, y: -12), control2: CGPoint(x: 15, y: -12))
            path.addLine(to: CGPoint(x: 15, y: 24))
            path.addQuadCurve(to: CGPoint(x: 9, y: 30), control: CGPoint(x: 15, y: 30))
            path.addLine(to: CGPoint(x: -9, y: 30))
            path.addQuadCurve(to: CGPoint(x: -15, y: 24), control: CGPoint(x: -15, y: 30))
            path.addLine(to: CGPoint(x: -15, y: -4))
            path.addCurve(to: CGPoint(x: -6, y: -20), control1: CGPoint(x: -15, y: -12), control2: CGPoint(x: -6, y: -12))
            path.closeSubpath()
        }
        context.fill(glass, with: .color(Color(hex: 0xBFE8DC).opacity(0.85)))
        context.fill(Path(roundedRect: CGRect(x: -7, y: -6, width: 14, height: 30), cornerRadius: 4), with: .color(Color(hex: 0xFFF3D6)))
        context.fill(Path(CGRect(x: -7, y: 6, width: 14, height: 4)), with: .color(Color(hex: 0xF4583F)))
        context.stroke(glass, with: .color(Color(hex: 0x2E7C73)), lineWidth: 2)
        context.fill(Path(roundedRect: CGRect(x: -7, y: -42, width: 14, height: 10), cornerRadius: 3), with: .color(Color(hex: 0xB07A45)))
        context.stroke(Path { $0.move(to: CGPoint(x: -9, y: 0)); $0.addLine(to: CGPoint(x: -9, y: 18)) },
                       with: .color(.white.opacity(0.8)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
    }
}
