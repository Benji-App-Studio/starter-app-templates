import SwiftUI

/// One arc of the Today ring: a track, and the accent trimmed over it when its habit is done.
struct RingSegment: View {
    let index: Int
    let total: Int
    let isFilled: Bool
    let size: CGFloat
    let stroke: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let circumference = Double.pi * (size - stroke)
        let slot = 1 / Double(total)
        let gap = total > 1 ? Double(Theme.Size.todayRingGap + stroke) / circumference : 0
        let start = Double(index) * slot + gap / 2
        let end = max(start + 0.001, Double(index + 1) * slot - gap / 2)
        let style = StrokeStyle(lineWidth: stroke, lineCap: .round)

        ZStack {
            Circle()
                .inset(by: stroke / 2)
                .trim(from: start, to: end)
                .stroke(Theme.track, style: style)
            Circle()
                .inset(by: stroke / 2)
                // Under Reduce Motion the arc does not sweep; it fades in at full length.
                .trim(from: start, to: isFilled || reduceMotion ? end : start)
                .stroke(Theme.accent, style: style)
                .opacity(isFilled ? 1 : 0)
        }
        .rotationEffect(.degrees(-90))
    }
}
