import SwiftUI

/// A mix's levels at a glance: one rounded bar per sound, as tall as its level, drawn in one tint
/// over the mix's light (`MixTile`). The column has a fixed width so tiles line up.
struct LevelBars: View {
    let sounds: [MixSound]
    let tint: Color

    private static let maxBars = 4

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xxs) {
            ForEach(sounds.prefix(Self.maxBars), id: \.id) { entry in
                Capsule()
                    .fill(tint)
                    .frame(
                        width: Theme.Size.levelBarWidth,
                        height: Theme.Size.levelBar * (Theme.Proportion.levelBarFloor + (1 - Theme.Proportion.levelBarFloor) * entry.volume)
                    )
            }
        }
        .frame(
            width: Theme.Size.levelBarWidth * Double(Self.maxBars) + Theme.Spacing.xxs * Double(Self.maxBars - 1),
            height: Theme.Size.levelBar,
            alignment: .bottomLeading
        )
        .accessibilityHidden(true)
    }
}
