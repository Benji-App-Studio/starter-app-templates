import SwiftUI

/// An illustrated page: art, a title, a paragraph, optional bullets and one button.
struct ScenePage: View {
    let art: Art
    let title: String
    var message: String?
    var bullets: [String] = []
    var artSize = Theme.Size.hero
    var buttonTitle = "Continue"
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                art.image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: artSize, maxHeight: artSize)
                VStack(spacing: Theme.Spacing.sm) {
                    Text(title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    if let message {
                        Text(message)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                if !bullets.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(bullets, id: \.self) { bullet in
                            Label {
                                Text(bullet).foregroundStyle(Theme.ink)
                            } icon: {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.mint)
                            }
                            .font(Theme.Typeface.label)
                        }
                    }
                    .card()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footerButton(buttonTitle, action: onContinue)
    }
}
