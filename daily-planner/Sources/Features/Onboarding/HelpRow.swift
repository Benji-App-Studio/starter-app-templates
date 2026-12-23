import SwiftUI

/// One "Dayline helps you…" line with its sticky note, in white on the colored intro page.
struct HelpRow: View {
    let image: String
    let text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(decorative: image)
                .resizable()
                .scaledToFit()
                .frame(width: 68, height: 68)
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.onAccent)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
