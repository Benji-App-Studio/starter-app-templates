import SwiftUI

/// A serif label with an SF subtitle and a switch on the right.
struct AccountToggleRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                Text(subtitle)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .tint(Theme.accent)
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .sensoryFeedback(.selection, trigger: isOn)
    }
}
