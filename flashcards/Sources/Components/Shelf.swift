import SwiftUI

/// Boxes side by side on a board, with a caption under each. Used in rows on Home, in folders and in the
/// library, where a row can run off the side of the screen.
struct Shelf<Item: Identifiable, Box: View, Caption: View>: View {
    let items: [Item]
    let boxWidth: CGFloat
    var spacing: CGFloat = Theme.Spacing.md
    @ViewBuilder let box: (Item) -> Box
    @ViewBuilder let caption: (Item) -> Caption

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom, spacing: spacing) {
                ForEach(items) { box($0).frame(width: boxWidth) }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .zIndex(1)
            ShelfBoard()
            HStack(alignment: .top, spacing: spacing) {
                ForEach(items) { caption($0).frame(width: boxWidth, alignment: .leading) }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
        }
    }
}

/// The board the boxes stand on: a lit top edge, a front, and its shadow on the wall.
struct ShelfBoard: View {
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Theme.boardTop).frame(height: 3)
            Rectangle().fill(Theme.board).frame(height: 7)
            LinearGradient(colors: [.black.opacity(0.09), .clear], startPoint: .top, endPoint: .bottom).frame(height: 7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}
