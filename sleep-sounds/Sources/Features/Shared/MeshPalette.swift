import SwiftUI

/// The nine mesh colors for a set of sound hues, resolved for the current appearance so they can
/// be blended frame by frame. The top row is shaded deeper for the status bar and header, the
/// middle row carries the hues, and the bottom row is the page background so the mesh melts
/// into the screen instead of ending on an edge.
enum MeshPalette {
    static let count = 9

    static func colors(for hues: [UInt32], in environment: EnvironmentValues) -> [Color.Resolved] {
        let base = Theme.background.resolve(in: environment)
        let tones = hues.isEmpty
            ? [Theme.accentDeep.resolve(in: environment)]
            : hues.prefix(3).map { Color(hex: $0).resolve(in: environment) }
        func tone(_ index: Int, shade: Double) -> Color.Resolved {
            blend(tones[index % tones.count], base, by: shade)
        }
        let shade = Theme.Tint.meshShade
        return [
            tone(0, shade: 0.74), tone(1, shade: 0.64), tone(2, shade: 0.74),
            tone(1, shade: shade), tone(0, shade: shade - 0.12), tone(2, shade: shade),
            base, base, base,
        ]
    }

    /// `from` moved `fraction` of the way to `to`.
    static func blend(_ from: Color.Resolved, _ to: Color.Resolved, by fraction: Double) -> Color.Resolved {
        let t = Float(min(1, max(0, fraction)))
        return Color.Resolved(
            red: from.red + (to.red - from.red) * t,
            green: from.green + (to.green - from.green) * t,
            blue: from.blue + (to.blue - from.blue) * t,
            opacity: from.opacity + (to.opacity - from.opacity) * t
        )
    }
}
