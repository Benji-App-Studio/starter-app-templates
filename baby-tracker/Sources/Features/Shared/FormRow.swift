import SwiftUI

/// A serif label on the left and a value or control on the right, one ledger line tall.
struct FormRow<Trailing: View>: View {
    let label: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(label)
                .font(Theme.Typeface.rowLabel)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.xs)
            trailing
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(minHeight: Theme.Size.row)
    }
}
