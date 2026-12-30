import SwiftUI

struct SubstituteTile: View {
    let kind: SubstituteKind
    let isConfigured: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                kind.art.image
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.tile)
                Text(kind.title)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .card(padding: Theme.Spacing.sm, fillsHeight: true)
            .overlay(alignment: .topTrailing) {
                if isConfigured {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.mint)
                        .padding(Theme.Spacing.xs)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityValue(isConfigured ? "Configured" : "")
    }
}
