import SwiftUI

/// An icon-only button whose whole 44 pt square is the tap target, with an optional disc behind
/// the glyph. Everything sits inside the label, so a tap anywhere on the disc counts.
struct GlyphButton: View {
    let title: String
    let symbol: String
    var font: Font = .body.weight(.semibold)
    var tint: Color = Theme.Darkroom.ink
    /// The disc's fill; nil draws the glyph alone.
    var disc: Color?
    var discSize: CGFloat = 36
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(font)
                .foregroundStyle(tint)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: discSize, height: discSize)
                .background {
                    if let disc { Circle().fill(disc) }
                }
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        // The disc has a fixed size, so the glyph stops growing with the text.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel(title)
    }
}
