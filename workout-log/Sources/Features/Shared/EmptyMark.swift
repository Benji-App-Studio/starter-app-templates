import SwiftUI

/// The drawn objects of the empty states, from the gym floor: an empty rack and stacked plates.
/// Drawn in a 120-point box and scaled to fit.
struct EmptyMark: View {
    enum Kind {
        case rack, plates
    }

    let kind: Kind

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 120
            context.scaleBy(x: scale, y: scale)
            switch kind {
            case .rack: drawRack(in: context)
            case .plates: drawPlates(in: context)
            }
        }
        .frame(width: Theme.Size.emptyMark, height: Theme.Size.emptyMark)
        .accessibilityHidden(true)
    }

    private func bar(_ rect: CGRect, radius: CGFloat = 3) -> Path {
        Path(roundedRect: rect, cornerRadius: radius)
    }

    private func drawRack(in context: GraphicsContext) {
        context.fill(bar(CGRect(x: 22, y: 14, width: 10, height: 92)), with: .color(Theme.raised))
        context.fill(bar(CGRect(x: 88, y: 14, width: 10, height: 92)), with: .color(Theme.raised))
        context.fill(bar(CGRect(x: 14, y: 104, width: 26, height: 6)), with: .color(Theme.hairline))
        context.fill(bar(CGRect(x: 80, y: 104, width: 26, height: 6)), with: .color(Theme.hairline))
        for y in [30.0, 46, 62, 78] {
            context.fill(bar(CGRect(x: 30, y: y, width: 8, height: 4), radius: 2), with: .color(Theme.muted))
            context.fill(bar(CGRect(x: 82, y: y, width: 8, height: 4), radius: 2), with: .color(Theme.muted))
        }
        context.fill(bar(CGRect(x: 18, y: 44, width: 84, height: 5), radius: 2.5), with: .color(Theme.accent))
    }

    private func drawPlates(in context: GraphicsContext) {
        context.fill(bar(CGRect(x: 16, y: 78, width: 88, height: 18), radius: 6), with: .color(Theme.raised))
        context.fill(bar(CGRect(x: 24, y: 58, width: 72, height: 18), radius: 6), with: .color(Theme.hairline))
        context.fill(bar(CGRect(x: 34, y: 38, width: 52, height: 18), radius: 6), with: .color(Theme.muted))
        context.fill(bar(CGRect(x: 44, y: 18, width: 32, height: 18), radius: 6), with: .color(Theme.accent))
    }
}
