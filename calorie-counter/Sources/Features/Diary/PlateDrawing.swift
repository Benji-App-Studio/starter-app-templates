import SwiftUI

/// An empty plate with a fork, a knife and a quarter of the ring, printed flat for empty states.
struct PlateDrawing: View {
    var size: CGFloat = Theme.Size.plateInline

    var body: some View {
        Canvas { context, canvas in
            let scale = canvas.width / 112
            context.scaleBy(x: scale, y: scale)

            // Laid out on a 112-point grid: fork 4–16, plate 24–88, knife 98–108, with a clear gap
            // between each piece so nothing touches.
            let plate = Path(ellipseIn: CGRect(x: 24, y: 26, width: 64, height: 64))
            context.fill(plate, with: .color(Theme.surface))
            context.stroke(plate, with: .color(Theme.hairline), lineWidth: 2)
            context.stroke(Path(ellipseIn: CGRect(x: 35, y: 37, width: 42, height: 42)), with: .color(Theme.hairline), lineWidth: 2)

            context.fill(Path(CGRect(x: 8, y: 26, width: 4, height: 64)), with: .color(Theme.secondary))
            var tines = Path()
            tines.move(to: CGPoint(x: 4, y: 26))
            tines.addLine(to: CGPoint(x: 4, y: 40))
            tines.addQuadCurve(to: CGPoint(x: 16, y: 40), control: CGPoint(x: 10, y: 48))
            tines.addLine(to: CGPoint(x: 16, y: 26))
            context.stroke(tines, with: .color(Theme.secondary), lineWidth: 3)

            context.fill(Path(CGRect(x: 98, y: 26, width: 4, height: 64)), with: .color(Theme.secondary))
            var blade = Path()
            blade.move(to: CGPoint(x: 102, y: 26))
            blade.addQuadCurve(to: CGPoint(x: 102, y: 58), control: CGPoint(x: 112, y: 42))
            context.stroke(blade, with: .color(Theme.secondary), lineWidth: 3)

            // A quarter of the ring on the plate's rim.
            var arc = Path()
            arc.addArc(center: CGPoint(x: 56, y: 58), radius: 32, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
            context.stroke(arc, with: .color(Theme.accent), style: StrokeStyle(lineWidth: 5, lineCap: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
