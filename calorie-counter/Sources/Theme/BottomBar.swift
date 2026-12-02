import SwiftUI

/// The pinned foot of onboarding and the paywall. Same layout in both, so the primary button sits at
/// exactly the same height: an optional note above it, the button, then one 44 pt links row
/// (Restore, Terms, Privacy on the paywall; reserved and empty on onboarding).
struct BottomBar<Links: View>: View {
    var note: String?
    let button: PrimaryButton
    @ViewBuilder let links: Links

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            if let note {
                Text(note)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, Theme.Spacing.xxs)
            }
            button
            HStack(spacing: Theme.Spacing.lg) {
                links
            }
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.linksRow)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xxs)
        .background(Theme.paper)
    }
}
