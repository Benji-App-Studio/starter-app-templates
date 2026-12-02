import SwiftUI

/// A mix at a glance: one rounded bar per sound, as tall as its level, in its own hue.
/// The column has a fixed width so names line up whatever the mix size.
struct LevelBars: View {
    let sounds: [MixSound]

    private static let maxBars = 4

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xxs) {
            ForEach(sounds.prefix(Self.maxBars), id: \.id) { entry in
                Capsule()
                    .fill(Color(hex: SoundLibrary.sound(entry.id).hue))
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
