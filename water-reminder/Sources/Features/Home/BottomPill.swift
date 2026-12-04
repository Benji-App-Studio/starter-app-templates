import SwiftUI

/// The pill at the bottom of Home: today's tips, or the running challenge.
struct BottomPill<Leading: View>: View {
    let title: String
    let trailing: String
    let tint: Color
    @ViewBuilder let leading: Leading
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                leading
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.line)
                    .frame(maxWidth: .infinity)
                Text(trailing)
                    .font(Theme.Typeface.caption2)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(height: Theme.Size.bottomPill)
            .background(tint, in: .capsule)
            .contentShape(.capsule)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .buttonStyle(PressStyle())
        .padding(.horizontal, Theme.Spacing.section)
    }
}
