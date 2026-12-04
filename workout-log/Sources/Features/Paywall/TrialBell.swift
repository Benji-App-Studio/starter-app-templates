import SwiftUI

/// A gold bell with a red "1" badge: the trial reminder page and the "trial has started" tour page.
struct TrialBell: View {
    var body: some View {
        Image(systemName: "bell.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(Theme.gold)
            .frame(width: Theme.Size.trialBellSize, height: Theme.Size.trialBellSize)
            .overlay(alignment: .topTrailing) {
                Text(verbatim: "1")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.onRecord)
                    .frame(width: Theme.Size.trialBellBadge, height: Theme.Size.trialBellBadge)
                    .background(Theme.record, in: .circle)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .accessibilityHidden(true)
    }
}
