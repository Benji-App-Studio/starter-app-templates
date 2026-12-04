import SwiftUI

/// The rest card's countdown: a ring that empties with the clock inside it. Redrawn by the caller's
/// timeline, so it moves in real time without an animation.
struct RestRing: View {
    let fraction: Double
    let remaining: TimeInterval
    let total: TimeInterval
    let isDone: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.track, lineWidth: Theme.Size.restRingStroke)
            Circle()
                .trim(from: 0, to: isDone ? 1 : fraction)
                .stroke(isDone ? Theme.success : Theme.accent, style: StrokeStyle(lineWidth: Theme.Size.restRingStroke, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text(isDone ? "Go!" : Formats.clock(remaining.rounded(.up)))
                    .font(Theme.Typeface.numeralMedium)
                    .foregroundStyle(isDone ? Theme.success : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.number)
                Text("of \(Formats.clock(total))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.label)
                    .opacity(isDone ? 0 : 1)
            }
            .padding(Theme.Size.restRingStroke + Theme.Spacing.xxs)
        }
        .frame(width: Theme.Size.restRing, height: Theme.Size.restRing)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isDone ? "Rest over" : "\(Int(remaining.rounded(.up))) seconds of rest left")
    }
}
