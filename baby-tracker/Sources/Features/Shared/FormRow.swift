import SwiftUI

/// A serif label on the left and a value or control on the right.
struct FormRow<Trailing: View>: View {
    let label: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        RowStack {
            Text(label)
                .font(Theme.Typeface.rowLabel)
                .foregroundStyle(Theme.ink)
        } value: {
            trailing
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(minHeight: Theme.Size.row)
    }
}
