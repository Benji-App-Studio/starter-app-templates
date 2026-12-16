import SwiftUI

/// A serif label on the left and a control on the right inside a field box ("Sex  Boy Girl Not sure").
/// Drops the control under the label when large text leaves no room beside it.
struct LabeledFieldRow<Trailing: View>: View {
    let label: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        FieldBox {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    labelText
                    Spacer(minLength: Theme.Spacing.xs)
                    trailing
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    labelText
                    trailing
                }
            }
        }
    }

    private var labelText: some View {
        Text(label)
            .font(Theme.Typeface.rowLabel)
            .foregroundStyle(Theme.ink)
    }
}
