import SwiftUI

/// Boxes in equal columns. The boxes of one row are always equally high, also when only one of them has
/// two lines of words.
struct OptionGrid<Item: Identifiable, Box: View>: View {
    let items: [Item]
    let columns: Int
    @ViewBuilder let box: (Int, Item) -> Box

    var body: some View {
        Grid(horizontalSpacing: Theme.Spacing.xs, verticalSpacing: Theme.Spacing.xs) {
            ForEach(Array(stride(from: 0, to: items.count, by: columns)), id: \.self) { start in
                GridRow {
                    ForEach(start..<start + columns, id: \.self) { index in
                        if items.indices.contains(index) {
                            box(index, items[index])
                        } else {
                            Color.clear.frame(height: 1)
                        }
                    }
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
