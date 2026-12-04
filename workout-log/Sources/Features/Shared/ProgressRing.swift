import SwiftUI

/// A ring that fills clockwise from the top. Content (a number, a label) sits in the middle.
struct ProgressRing<Content: View>: View {
    /// 0…1.
    let value: Double
    var tint: Color = Theme.accent
    var lineWidth: CGFloat = Theme.Size.ringStroke
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            Circle().stroke(Theme.track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(value, 0), 1))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            content
        }
        .padding(lineWidth / 2)
        .animation(Motion.fill, value: value)
    }
}

extension ProgressRing where Content == EmptyView {
    init(value: Double, tint: Color = Theme.accent, lineWidth: CGFloat = Theme.Size.ringStroke) {
        self.init(value: value, tint: tint, lineWidth: lineWidth) { EmptyView() }
    }
}
