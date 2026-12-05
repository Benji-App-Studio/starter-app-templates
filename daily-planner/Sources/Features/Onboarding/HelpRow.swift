import SwiftUI

/// One "Dayline helps you…" line with its sticky note.
struct HelpRow: View {
    let image: String
    let text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(decorative: image)
                .resizable()
                .scaledToFit()
                .frame(width: 112, height: 112)
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
