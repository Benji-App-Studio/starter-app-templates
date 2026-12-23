import SwiftUI

/// The dotted line that threads the timeline together, under the capsules.
struct DashedConnector: View {
    var color: Color = Theme.muted.opacity(0.5)

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                path.move(to: CGPoint(x: proxy.size.width / 2, y: 0))
                path.addLine(to: CGPoint(x: proxy.size.width / 2, y: proxy.size.height))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 5]))
        }
        .frame(width: Theme.Size.capsule)
        .accessibilityHidden(true)
    }
}
