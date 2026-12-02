import SwiftUI

/// The pinned foot of onboarding and the paywall. Same layout in both, so the primary button sits at
/// exactly the same height: an optional note above it, the button, then one compact 44 pt links row
/// (Restore, Terms, Privacy on the paywall; reserved and empty on onboarding), same bottom inset.
struct BottomActionBar<Links: View>: View {
    var note: String?
    var wash: Mood?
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
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Theme.Spacing.xxs)
            }
            button
            HStack(spacing: Theme.Spacing.lg) {
                links
            }
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .dynamicTypeSize(...Theme.Size.fixedControlType)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xxs)
        .background { MoodWash(mood: wash).ignoresSafeArea() }
    }
}
