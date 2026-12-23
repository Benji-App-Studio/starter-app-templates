import SwiftUI

/// Week, Month, Year and All as four equal outlined boxes. Two rows of two at the largest text
/// sizes.
struct RangeBoxes: View {
    @Binding var range: ActivityRange
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let columns = typeSize.isAccessibilitySize ? 2 : ActivityRange.allCases.count
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: columns),
                  spacing: Theme.Spacing.xs) {
            ForEach(ActivityRange.allCases) { option in
                OptionBox(title: option.title, isSelected: range == option, fillsWidth: true) { range = option }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Range")
    }
}
