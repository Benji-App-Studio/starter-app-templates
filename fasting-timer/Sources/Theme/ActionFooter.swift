import SwiftUI

/// The bottom of onboarding and the paywall, built once so the primary button sits at exactly the
/// same height on both: an optional caption, the button, then a 44 pt links row (empty on
/// onboarding), with the same bottom inset.
struct ActionFooter<Caption: View, Links: View>: View {
    let title: String
    var shortTitle: String?
    var isLoading = false
    var isEnabled = true
    let action: () -> Void
    @ViewBuilder var caption: Caption
    @ViewBuilder var links: Links

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            caption
            PrimaryButton(title: title, shortTitle: shortTitle, isLoading: isLoading, isEnabled: isEnabled, action: action)
            HStack(spacing: Theme.Spacing.xl) {
                links
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.linksRow)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xs)
    }
}
