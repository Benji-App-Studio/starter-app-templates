import SwiftUI

/// An icon in a tinted circle beside a line of text.
struct BulletRow: View {
    let symbol: String
    let tint: Color
    let text: String

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(tint.opacity(0.16), in: .circle)
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
