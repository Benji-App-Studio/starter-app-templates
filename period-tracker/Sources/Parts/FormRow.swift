import SwiftUI

/// A name and its control on one line, or one under the other when the text is very large.
struct FormRow<Control: View>: View {
    let title: String
    @ViewBuilder let control: Control
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let isLarge = textSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        layout {
            Text(title).frame(maxWidth: .infinity, alignment: .leading)
            control.padding(.leading, isLarge ? -12 : 0)
        }
        .padding(.vertical, isLarge ? Theme.Spacing.xs : 0)
        .frame(minHeight: Theme.Size.row)
    }
}
