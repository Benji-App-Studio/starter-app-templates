import SwiftUI

/// A count of leaves, the app's own currency (a leaf is also a page): earned by reading, spent on looks.
struct LeafLabel: View {
    let count: Int
    var font: Font = Theme.Typeface.label

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: "leaf.fill")
            Text(count, format: .number)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .font(font)
        .foregroundStyle(Theme.forest)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(count) leaves")
    }
}
