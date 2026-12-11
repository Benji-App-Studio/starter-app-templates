import SwiftUI

/// The floating "Limited Time Offer" chip on the Plan tab, counting down while the offer runs.
struct OfferBadge: View {
    let deadline: Date
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let left = max(0, Int(deadline.timeIntervalSince(context.date)))
                VStack(spacing: Theme.Spacing.xxs) {
                    Text("\(OfferConfig.percentOff)% off")
                        .font(Theme.Typeface.badge)
                    Text(String(format: "%02d:%02d", left / 60, left % 60))
                        .font(Theme.Typeface.headline.monospacedDigit())
                        .contentTransition(.numericText(countsDown: true))
                        .motion(Motion.tick, value: left)
                }
                .foregroundStyle(Theme.onGold)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.gold, in: .rect(cornerRadius: Theme.Radius.row))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Limited time offer, \(OfferConfig.percentOff) percent off, \(left / 60) minutes left")
            }
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
