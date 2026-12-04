import SwiftUI

/// The pinned bottom of every onboarding page: an optional text link above the button (Skip,
/// Maybe later), the shared `ActionDock`, and on the welcome page a link in its row under the button.
struct OnboardingDock: View {
    let title: String
    var isEnabled = true
    var isLoading = false
    var linkTitle: String?
    /// The link sits above the button; otherwise in the links row under it.
    var linkAbove = true
    var onLink: () -> Void = {}
    let action: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            if let linkTitle, linkAbove {
                Button(linkTitle, action: onLink)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.muted)
                    .frame(minWidth: Theme.Size.linkMinWidth, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
            }
            ActionDock(title: title, isEnabled: isEnabled, isLoading: isLoading, action: action) {
                if let linkTitle, !linkAbove {
                    Button(linkTitle, action: onLink)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                        .buttonStyle(PressStyle())
                }
            }
        }
        .background(Theme.background)
    }
}
