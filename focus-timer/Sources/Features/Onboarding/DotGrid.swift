import SwiftUI

/// Up to eight small dots in two rows of four: a daily goal at a glance.
struct DotGrid: View {
    let count: Int
    let tint: Color

    private static let perRow = Theme.Size.goalGlyphPerRow
    private static let dot = Theme.Size.goalGlyphDot

    var body: some View {
        Grid(horizontalSpacing: Self.dot / 2, verticalSpacing: Self.dot / 2) {
            ForEach(0..<2, id: \.self) { row in
                GridRow {
                    ForEach(0..<Self.perRow, id: \.self) { column in
                        Circle()
                            .fill(row * Self.perRow + column < count ? tint : Theme.hairline)
                            .frame(width: Self.dot, height: Self.dot)
                    }
                }
            }
        }
    }
}
