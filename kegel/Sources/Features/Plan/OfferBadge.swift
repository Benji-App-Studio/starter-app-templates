import SwiftUI

/// The floating "Limited Time Offer" chip on the Plan tab, counting down while the offer runs. It
/// disappears by itself when the clock reaches zero.
struct OfferBadge: View {
    let deadline: Date
    let action: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let left = max(0, Int(deadline.timeIntervalSince(context.date).rounded(.up)))
            if left > 0 {
                Button(action: action) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text("\(OfferConfig.percentOff)% off")
                            .font(Theme.Typeface.badge)
                        Text(Duration.seconds(left).formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2))))
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .contentTransition(.numericText(countsDown: true))
                            .motion(Motion.tick, value: left)
                    }
                    .foregroundStyle(Theme.onGold)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.gold, in: .rect(cornerRadius: Theme.Radius.row))
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Limited time offer, \(OfferConfig.percentOff) percent off, \(left / 60) minutes left")
                .transition(.opacity)
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
