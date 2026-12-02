import SwiftUI

/// The pinned bottom of onboarding and the paywall. Both use this one view inside
/// `safeAreaInset(edge: .bottom)`, so the primary button sits at exactly the same height in both:
/// an optional note above it (it grows upward), the button, then a fixed 44 pt links row that is
/// empty on onboarding and holds Restore, Terms and Privacy on the paywall.
struct ActionDock<Links: View>: View {
    var note: String?
    let title: String
    var isEnabled = true
    var isLoading = false
    let action: () -> Void
    @ViewBuilder let links: Links

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            if let note {
                Text(note)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .contentTransition(.opacity)
            }
            PrimaryButton(title: title, isLoading: isLoading, isEnabled: isEnabled, action: action)
            HStack(spacing: Theme.Spacing.xl) {
                links
            }
            .font(Theme.Typeface.caption)
            .lineLimit(1)
            .minimumScaleFactor(Theme.Fit.label)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.linksRow)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }
}

extension ActionDock where Links == EmptyView {
    /// No links: the row stays, empty, so the button does not move.
    init(note: String? = nil, title: String, isEnabled: Bool = true, isLoading: Bool = false, action: @escaping () -> Void) {
        self.init(note: note, title: title, isEnabled: isEnabled, isLoading: isLoading, action: action) {
            EmptyView()
        }
    }
}
