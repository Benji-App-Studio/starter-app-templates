import SwiftUI

/// A card on the Tools tab: TOOL or GAME, a big symbol in a glowing well, the name and one line.
struct ToolCard: View {
    let kind: String
    let title: String
    let detail: String
    let symbol: String
    let color: Color
    let isLarge: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(alignment: .top) {
                    Overline(text: kind, color: color)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(Theme.Typeface.caption.weight(.bold))
                        .foregroundStyle(Theme.muted)
                }
                Image(systemName: symbol)
                    .font(.system(size: isLarge ? Theme.Size.badge * 0.6 : Theme.Size.iconWell * 0.8, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(maxWidth: .infinity, minHeight: isLarge ? Theme.Size.badge * 1.2 : Theme.Size.thumb + Theme.Spacing.md)
                    .neonGlow(color)
                    .accessibilityHidden(true)
                Text(title)
                    .font(isLarge ? Theme.Typeface.title2 : Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(Theme.Spacing.md)
            .background(
                LinearGradient(colors: [color.opacity(0.18), Theme.surface], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: .rect(cornerRadius: Theme.Radius.card)
            )
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(color.opacity(0.35), lineWidth: Theme.Stroke.hairline))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
