import SwiftUI

/// "Recurring reminder ... Add": a drawing, what it adds, and a plus.
struct ReminderAddRow: View {
    let title: String
    let art: String
    let action: () -> Void
    @ScaledMetric(relativeTo: .title3) private var column: CGFloat = 34

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if !typeSize.isAccessibilitySize {
                    ArtIcon(name: art, size: min(column, 44))
                }
                Text(title)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: "plus")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Add \(title.lowercased())")
    }
}
