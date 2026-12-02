import SwiftUI

/// An open journal with a few coloured day squares, for an empty year.
struct EmptyJournalDrawing: View {
    var body: some View {
        Canvas { context, size in
            let s = size.width / 128
            let page = Path(roundedRect: CGRect(x: 10 * s, y: 12 * s, width: 108 * s, height: 76 * s), cornerRadius: 12 * s)
            context.fill(page, with: .color(Theme.lifted))
            context.stroke(page, with: .color(Theme.hairline), lineWidth: 2 * s)
            var spine = Path()
            spine.move(to: CGPoint(x: 64 * s, y: 12 * s))
            spine.addLine(to: CGPoint(x: 64 * s, y: 88 * s))
            context.stroke(spine, with: .color(Theme.hairline), lineWidth: 2 * s)
            for y in [30.0, 42, 54, 66] {
                var line = Path()
                line.move(to: CGPoint(x: 22 * s, y: y * s))
                line.addLine(to: CGPoint(x: 54 * s, y: y * s))
                context.stroke(line, with: .color(Theme.hairline), style: StrokeStyle(lineWidth: 3 * s, lineCap: .round))
            }
            let squares: [(CGFloat, CGFloat, Color)] = [
                (74, 26, Theme.mood(.good)), (90, 26, Theme.mood(.great)), (74, 42, Theme.mood(.okay)),
                (90, 42, Theme.emptyDay), (74, 58, Theme.emptyDay), (90, 58, Theme.emptyDay),
            ]
            for (x, y, color) in squares {
                context.fill(Path(roundedRect: CGRect(x: x * s, y: y * s, width: 12 * s, height: 12 * s), cornerRadius: 3.5 * s), with: .color(color))
            }
        }
        .frame(width: Theme.Size.journalDrawing.width, height: Theme.Size.journalDrawing.height)
        .accessibilityHidden(true)
    }
}
