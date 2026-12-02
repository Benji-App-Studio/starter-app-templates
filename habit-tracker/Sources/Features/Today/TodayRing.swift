import SwiftUI

/// The Today hero: one arc per habit due today, each trimming to full as its habit is checked off.
/// With nothing due, a quiet dotted ring.
struct TodayRing<Center: View>: View {
    let total: Int
    let done: Int
    var size: CGFloat = Theme.Size.todayRing
    var stroke: CGFloat = Theme.Size.todayRingStroke
    @ViewBuilder let center: Center

    var body: some View {
        ZStack {
            if total == 0 {
                Circle()
                    .inset(by: stroke / 2)
                    .stroke(Theme.track, style: StrokeStyle(lineWidth: stroke, lineCap: .round, dash: [0, stroke + Theme.Spacing.xs]))
            } else {
                ForEach(0..<total, id: \.self) { index in
                    RingSegment(
                        index: index,
                        total: total,
                        isFilled: index < done,
                        size: size,
                        stroke: stroke
                    )
                }
            }
            center
                .padding(stroke * 2)
        }
        .frame(width: size, height: size)
        .animation(Motion.ring, value: done)
    }
}
