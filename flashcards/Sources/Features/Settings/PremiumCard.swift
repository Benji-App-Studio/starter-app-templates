import SwiftUI

struct PremiumCard: View {
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                Image("art-mark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(isActive ? "Premium is active" : "Try \(AppConfig.name) Premium")
                        .font(Theme.Typeface.headline)
                    Text(isActive ? "Every deck, style and preset is unlocked." : "All starter decks, card styles and presets.")
                        .font(Theme.Typeface.caption)
                        .opacity(0.85)
                }
                .foregroundStyle(Theme.onAccent)
                Spacer(minLength: 0)
                if !isActive {
                    Image(systemName: "chevron.right").fontWeight(.semibold).foregroundStyle(Theme.onAccent)
                }
            }
            .padding(Theme.Spacing.md)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .disabled(isActive)
    }
}
