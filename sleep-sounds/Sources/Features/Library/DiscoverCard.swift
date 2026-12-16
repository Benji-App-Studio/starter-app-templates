import SwiftUI

/// "Find something you love": an illustrated card that sends the person somewhere useful.
struct DiscoverCard: View {
    let title: String
    let image: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.sm) {
                Image(decorative: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 84)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .padding(Theme.Spacing.md)
            .frame(maxHeight: .infinity)
            .frame(minHeight: 156)
            .background(Theme.surface.opacity(0.7), in: .rect(cornerRadius: Theme.Radius.card))
            .overlay { RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.ink.opacity(0.08), lineWidth: Theme.Stroke.hairline) }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
