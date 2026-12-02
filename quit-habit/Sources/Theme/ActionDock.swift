import SwiftUI

/// The bottom of onboarding and the paywall, placed the same way in both so the primary button sits
/// at exactly the same height: an optional note above it, the button, then one compact 44 pt links
/// row (Restore, Terms, Privacy on the paywall; reserved and empty on onboarding).
struct ActionDock<Links: View>: View {
    var note: String?
    let title: String
    var isLoading = false
    var isEnabled = true
    let action: () -> Void
    @ViewBuilder let links: Links

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if let note {
                Text(note)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)
            }
            PrimaryButton(title: title, isLoading: isLoading, isEnabled: isEnabled, action: action)
            links
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.linksRow)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xxs)
        .background(Theme.background)
    }
}
