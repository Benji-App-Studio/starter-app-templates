import SwiftUI

/// The "Limited time offer" banner at the top of the Plan tab, counting down while the offer runs.
/// It sits in the page, so it never covers a plan card, and goes by itself at zero.
struct OfferBadge: View {
    let deadline: Date
    let action: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let left = max(0, Int(deadline.timeIntervalSince(context.date).rounded(.up)))
            if left > 0 {
                Button(action: action) {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: "gift.fill")
                            .font(Theme.Typeface.headline)
                            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                            .background(Theme.onGold.opacity(0.12), in: .circle)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Limited time offer")
                                .font(Theme.Typeface.headline)
                            Text("\(OfferConfig.percentOff)% off Premium")
                                .font(Theme.Typeface.caption)
                                .opacity(0.8)
                        }
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(Duration.seconds(left).formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2))))
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .contentTransition(.numericText(countsDown: true))
                            .motion(Motion.tick, value: left)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.onGold.opacity(0.12), in: .capsule)
                    }
                    .foregroundStyle(Theme.onGold)
                    .padding(Theme.Spacing.sm)
                    .background(Theme.gold, in: .rect(cornerRadius: Theme.Radius.card))
                }
                .buttonStyle(PressStyle())
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel("Limited time offer, \(OfferConfig.percentOff) percent off, \(left / 60) minutes left")
                .transition(.opacity)
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
