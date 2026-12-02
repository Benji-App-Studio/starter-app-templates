import SwiftUI

/// A small drawn receipt with nothing on it yet: three ruled lines and a dot of ledger green.
struct BlankReceipt: View {
    var body: some View {
        Canvas { context, size in
            let paper = CGRect(x: size.width * 0.2, y: size.height * 0.06, width: size.width * 0.6, height: size.height * 0.86)
            var outline = Path()
            outline.move(to: CGPoint(x: paper.minX, y: paper.minY))
            outline.addLine(to: CGPoint(x: paper.maxX, y: paper.minY))
            outline.addLine(to: CGPoint(x: paper.maxX, y: paper.maxY))
            // A torn, zigzag bottom edge.
            let teeth = 6
            let step = paper.width / CGFloat(teeth)
            for tooth in 0..<teeth {
                let x = paper.maxX - CGFloat(tooth) * step
                outline.addLine(to: CGPoint(x: x - step / 2, y: paper.maxY - step / 2))
                outline.addLine(to: CGPoint(x: x - step, y: paper.maxY))
            }
            outline.closeSubpath()
            context.fill(outline, with: .color(Theme.raised))
            context.stroke(outline, with: .color(Theme.sketch), lineWidth: Theme.Stroke.sketch)

            let inset = paper.width * 0.2
            for (index, share) in [0.7, 0.45, 0.55].enumerated() {
                let y = paper.minY + paper.height * (0.22 + 0.2 * CGFloat(index))
                var line = Path()
                line.move(to: CGPoint(x: paper.minX + inset, y: y))
                line.addLine(to: CGPoint(x: paper.minX + inset + (paper.width - inset * 2) * share, y: y))
                context.stroke(line, with: .color(Theme.sketchFaint), style: StrokeStyle(lineWidth: Theme.Stroke.sketchLine, lineCap: .round))
            }
            let radius = Theme.Size.sketchDot / 2
            let dot = CGRect(x: paper.maxX - inset - radius, y: paper.minY + paper.height * 0.62 - radius, width: Theme.Size.sketchDot, height: Theme.Size.sketchDot)
            context.fill(Path(ellipseIn: dot), with: .color(Theme.accent))
        }
        .accessibilityHidden(true)
    }
}
