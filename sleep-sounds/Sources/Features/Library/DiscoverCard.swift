import SwiftUI

/// "Find something you love": an illustrated card that sends the person somewhere useful.
struct DiscoverCard: View {
    let title: String
    let image: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Image(decorative: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 72)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.md)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
