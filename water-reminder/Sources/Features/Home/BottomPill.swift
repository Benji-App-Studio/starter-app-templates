import SwiftUI

/// The pill at the bottom of Home: today's tips, or the running challenge.
struct BottomPill<Leading: View>: View {
    let title: String
    let trailing: String
    let tint: Color
    var ink: Color = Theme.ink
    @ViewBuilder let leading: Leading
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                leading
                Text(title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.line)
                    .frame(maxWidth: .infinity)
                Text(trailing)
                    .font(Theme.Typeface.caption2)
                    .foregroundStyle(ink.opacity(0.7))
                    .monospacedDigit()
            }
            .padding(.leading, Theme.Spacing.sm)
            .padding(.trailing, Theme.Spacing.lg)
            .frame(height: Theme.Size.bottomPill)
            .background(tint, in: .capsule)
            .contentShape(.capsule)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .buttonStyle(PressStyle())
        .padding(.horizontal, Theme.Spacing.lg)
    }
}
