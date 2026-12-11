import SwiftUI

/// The words of a card in its theme's typeface and color. Shrinks rather than clips on long lines.
struct CardText: View {
    let text: String
    let theme: CardTheme
    /// Point size before Dynamic Type. The feed uses the default; tiles pass a small one.
    var baseSize: CGFloat = 30
    @ScaledMetric(relativeTo: .title) private var scale: CGFloat = 1

    var body: some View {
        Text(theme.uppercase ? text.uppercased() : text)
            .font(theme.font.font(size: baseSize * min(scale, 1.6)))
            .foregroundStyle(theme.textColor)
            .multilineTextAlignment(.center)
            .lineSpacing(baseSize * 0.16)
            .minimumScaleFactor(0.5)
            .shadow(color: .black.opacity(theme.lightText ? 0.35 : 0), radius: 6, y: 1)
    }
}
