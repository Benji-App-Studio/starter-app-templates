import SwiftUI

/// A white tile with a heavy border and a split line, like a flip clock. The text flips in once.
struct SplitFlapTile: View {
    let text: String
    var font: Font = Theme.Typeface.number
    var color: Color = Theme.leaf
    @State private var flipped = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minWidth: 56)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.chip))
            .overlay {
                Rectangle()
                    .fill(Theme.ink.opacity(0.15))
                    .frame(height: 1)
            }
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.ink, lineWidth: 3))
            .rotation3DEffect(.degrees(flipped || reduceMotion ? 0 : -90), axis: (x: 1, y: 0, z: 0), anchor: .center)
            .onAppear {
                withAnimation(.smooth(duration: 0.5).delay(0.2)) { flipped = true }
            }
    }
}
