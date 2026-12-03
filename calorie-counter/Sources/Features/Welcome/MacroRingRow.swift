import SwiftUI

/// Macro rings in one row, or two per row at accessibility text sizes so nothing is cut off.
struct MacroRingRow<Content: View>: View {
    let count: Int
    @ViewBuilder let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let columns = typeSize.isAccessibilitySize ? min(count, 2) : count
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm, alignment: .top), count: columns),
                  spacing: Theme.Spacing.md) {
            content
        }
    }
}
