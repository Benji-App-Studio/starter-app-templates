import SwiftUI

/// An empty plate with a fork, a knife and a quarter of the ring, printed flat for empty states.
struct PlateDrawing: View {
    var size: CGFloat = Theme.Size.plateInline

    var body: some View {
        Canvas { context, canvas in
            let scale = canvas.width / 112
            context.scaleBy(x: scale, y: scale)

            let plate = Path(ellipseIn: CGRect(x: 16, y: 18, width: 80, height: 80))
            context.fill(plate, with: .color(Theme.surface))
            context.stroke(plate, with: .color(Theme.hairline), lineWidth: 2)
            context.stroke(Path(ellipseIn: CGRect(x: 29, y: 31, width: 54, height: 54)), with: .color(Theme.hairline), lineWidth: 2)

            context.fill(Path(CGRect(x: 12, y: 26, width: 4, height: 60)), with: .color(Theme.secondary))
            var tines = Path()
            tines.move(to: CGPoint(x: 8, y: 26))
            tines.addLine(to: CGPoint(x: 8, y: 40))
            tines.addQuadCurve(to: CGPoint(x: 20, y: 40), control: CGPoint(x: 14, y: 48))
            tines.addLine(to: CGPoint(x: 20, y: 26))
            context.stroke(tines, with: .color(Theme.secondary), lineWidth: 3)

            context.fill(Path(CGRect(x: 96, y: 26, width: 4, height: 60)), with: .color(Theme.secondary))
            var blade = Path()
            blade.move(to: CGPoint(x: 96, y: 26))
            blade.addQuadCurve(to: CGPoint(x: 96, y: 58), control: CGPoint(x: 84, y: 42))
            context.stroke(blade, with: .color(Theme.secondary), lineWidth: 3)

            var arc = Path()
            arc.addArc(center: CGPoint(x: 56, y: 58), radius: 40, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
            context.stroke(arc, with: .color(Theme.accent), lineWidth: 6)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
