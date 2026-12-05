import SwiftUI

/// The small gold "3 days free trial" tag by the purchase button.
struct TrialTag: View {
    let days: Int

    var body: some View {
        Label("\(days) days free trial", systemImage: "crown.fill")
            .font(Theme.Typeface.badge)
            .foregroundStyle(Theme.gold)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(Theme.goldSoft, in: .capsule)
    }
}
