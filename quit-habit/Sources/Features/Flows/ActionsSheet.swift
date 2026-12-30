import SwiftUI

/// The + menu: Nimbus asks, "I feel like smoking" first, then the six things to log.
struct ActionsSheet: View {
    @Environment(Router.self) private var router
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            GustStack(spacing: Theme.Spacing.lg, from: 0) {
                MascotBubble(text: "What would you like to do now?", art: .nimbusWave)
                PrimaryButton(title: "I feel like smoking", systemImage: "flame", tint: Theme.mint, foreground: Theme.onMint) {
                    router.open(.craving(overcame: false))
                }
                EvenGrid(columns: typeSize.isAccessibilitySize ? 1 : 2) {
                    ForEach(ActionTile.allCases) { tile in
                        Button {
                            router.open(tile.sheet)
                        } label: {
                            ToolTile(title: tile.title, symbol: tile.symbol, tint: tile.tint)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .under(FlowHeader(leading: .close, onLeading: router.close))
    }
}
