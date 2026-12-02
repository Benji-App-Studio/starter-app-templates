import SwiftUI

/// Three ruled bars on a baseline, the last one outlined in ledger green, waiting for data.
struct WaitingBars: View {
    var body: some View {
        Canvas { context, size in
            let baseline = size.height * 0.88
            let width = size.width * 0.16
            let heights = [0.32, 0.5, 0.68]
            for (index, share) in heights.enumerated() {
                let x = size.width * (0.18 + 0.25 * CGFloat(index))
                let rect = CGRect(x: x, y: baseline - size.height * share, width: width, height: size.height * share)
                let bar = Path(roundedRect: rect, cornerRadius: Theme.Radius.cell)
                if index == heights.count - 1 {
                    context.stroke(bar, with: .color(Theme.accent), lineWidth: Theme.Stroke.outline)
                } else {
                    context.fill(bar, with: .color(Theme.track))
                }
            }
            var axis = Path()
            axis.move(to: CGPoint(x: size.width * 0.08, y: baseline))
            axis.addLine(to: CGPoint(x: size.width * 0.92, y: baseline))
            context.stroke(axis, with: .color(Theme.sketch), lineWidth: Theme.Stroke.sketch)
        }
        .accessibilityHidden(true)
    }
}
