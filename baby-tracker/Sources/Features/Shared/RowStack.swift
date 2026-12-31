import SwiftUI

/// A label and its value at the two ends of a row. With very large text the value goes under the label,
/// so neither is cut or broken inside a word.
struct RowStack<Label: View, Value: View>: View {
    @ViewBuilder let label: Label
    @ViewBuilder let value: Value
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isStacked = typeSize.isAccessibilitySize
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout {
            label
            if !isStacked { Spacer(minLength: Theme.Spacing.xs) }
            HStack(spacing: Theme.Spacing.sm) { value }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, isStacked ? Theme.Spacing.xs : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
