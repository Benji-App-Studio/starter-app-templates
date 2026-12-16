import SwiftUI

/// "Recurring reminder ... Add": a line icon, serif label, and "Add" on the right.
struct ReminderAddRow: View {
    let title: String
    let symbol: String
    let action: () -> Void
    @ScaledMetric(relativeTo: .title3) private var column: CGFloat = 34

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Group {
                    if symbol.contains("-") {
                        ArtIcon(name: symbol, size: column)
                    } else {
                        Image(systemName: symbol).font(.title2.weight(.light)).foregroundStyle(Theme.ink)
                    }
                }
                .frame(width: column)
                .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text("Add")
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.ink)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add \(title.lowercased())")
    }
}
