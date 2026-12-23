import SwiftUI

/// A card on the Tools tab: TOOL or GAME, its glossy illustration on a soft glow, the name and one
/// line. The large one (Metronome) puts the art beside the words.
struct ToolCard: View {
    let kind: String
    let title: String
    let detail: String
    let art: String
    let color: Color
    let isLarge: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            Group {
                // At accessibility sizes the art goes above the words so they keep the full width.
                if isLarge, !typeSize.isAccessibilitySize {
                    HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                        words
                        Spacer(minLength: 0)
                        artwork(size: Theme.Size.badge * 1.35)
                    }
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        artwork(size: Theme.Size.badge * (isLarge ? 1.2 : 0.85))
                            .frame(maxWidth: .infinity)
                        words
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(Theme.Spacing.md)
            .background(
                LinearGradient(colors: [color.opacity(isLarge ? 0.32 : 0.18), Theme.surface], startPoint: .topTrailing, endPoint: .bottomLeading),
                in: .rect(cornerRadius: Theme.Radius.card)
            )
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(color.opacity(0.35), lineWidth: Theme.Stroke.hairline))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Overline(text: kind, color: color)
            Text(title)
                .font(isLarge ? Theme.Typeface.title : Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(detail)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func artwork(size: CGFloat) -> some View {
        Image(art)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .background {
                Circle()
                    .fill(RadialGradient(colors: [color.opacity(0.35), .clear], center: .center, startRadius: 0, endRadius: size * 0.55))
            }
            .accessibilityHidden(true)
    }
}
