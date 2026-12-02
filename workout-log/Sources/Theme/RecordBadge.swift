import SwiftUI

/// The red PR mark. Takes the set-number slot in the live table; fades in, never pops.
struct RecordBadge: View {
    var body: some View {
        Text("PR")
            .font(Theme.Typeface.badge)
            .foregroundStyle(Theme.onRecord)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xxs / 2)
            .background(Theme.record, in: .rect(cornerRadius: Theme.Radius.small))
            .accessibilityLabel("Personal record")
    }
}
