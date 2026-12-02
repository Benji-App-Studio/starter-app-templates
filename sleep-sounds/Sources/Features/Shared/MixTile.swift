import SwiftUI

/// A mix as a small square of its own light: a still mesh of its hues, with its levels as bars in
/// ink across the bottom. The same colours the mixer's mesh would fill the room with.
struct MixTile: View {
    let sounds: [MixSound]

    @Environment(\.self) private var environment

    var body: some View {
        MeshGradient(width: 3, height: 3, points: MeshDrift.points(time: 0), colors: colors)
            .overlay(alignment: .bottom) {
                LevelBars(sounds: sounds, tint: Theme.ink.opacity(Theme.Tint.tileBars))
                    .padding(.bottom, Theme.Spacing.xs)
            }
            .frame(width: Theme.Size.mixTile, height: Theme.Size.mixTile)
            .clipShape(.rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
            }
            .accessibilityHidden(true)
    }

    /// The mix's first three hues shaded toward the page, turned a step on each row so every
    /// corner of the tile holds a different one.
    private var colors: [Color] {
        let base = Theme.background.resolve(in: environment)
        let hues = sounds.prefix(3).map { SoundLibrary.sound($0.id).hue }
        let tones = hues.isEmpty
            ? [Theme.accentDeep.resolve(in: environment)]
            : hues.map { MeshPalette.blend(Color(hex: $0).resolve(in: environment), base, by: Theme.Tint.meshShade) }
        let order = [0, 1, 2, 2, 0, 1, 1, 2, 0]
        return order.map { Color(tones[$0 % tones.count]) }
    }
}
