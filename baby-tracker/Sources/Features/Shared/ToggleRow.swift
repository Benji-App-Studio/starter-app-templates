import SwiftUI

/// A label with a switch on the right, and a line under it where the label needs one.
struct ToggleRow: View {
    let label: String
    var detail: String?
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                if let detail {
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
        }
        .tint(Theme.accent)
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .sensoryFeedback(.selection, trigger: isOn)
    }
}
