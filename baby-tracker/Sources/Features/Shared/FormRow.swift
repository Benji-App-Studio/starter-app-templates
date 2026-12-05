import SwiftUI

/// A label on the left and a value or control on the right, at least 52 pt tall.
struct FormRow<Trailing: View>: View {
    let label: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(label)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.xs)
            trailing
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 52)
    }
}
