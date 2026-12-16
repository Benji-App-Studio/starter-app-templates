import SwiftUI

/// The + sheet: "I feel like smoking" and the six things to log.
struct ActionsSheet: View {
    @Environment(Router.self) private var router
    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        VStack(spacing: 0) {
            FlowHeader(leading: .close, onLeading: router.close)
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    PrimaryButton(title: "I feel like smoking", systemImage: "flame", tint: Theme.mint, foreground: Theme.onMint) {
                        router.open(.craving(overcame: false))
                    }
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                        ForEach(ActionTile.allCases) { tile in
                            ActionTileButton(tile: tile) { router.open(tile.sheet) }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Theme.background)
    }
}
