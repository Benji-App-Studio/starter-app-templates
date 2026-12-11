import SwiftUI

/// The pain number on its colour, or a dash when it was not recorded.
struct PainBadge: View {
    let pain: Int?

    var body: some View {
        Text(pain.map(String.init) ?? "–")
            .font(Theme.Typeface.title3.monospacedDigit())
            .foregroundStyle(pain.map(Theme.onPain) ?? Theme.muted)
            .frame(width: Theme.Size.iconWell + Theme.Spacing.xs, height: Theme.Size.iconWell + Theme.Spacing.xs)
            .background(pain.map(Theme.pain) ?? Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel(pain.map { "Pain \($0)" } ?? "Pain not recorded")
    }
}
