import SwiftUI

/// The shared page shape: scrolling content above the progress dots and one pinned main button,
/// inset from the edges and sitting on a soft halo, over the cloud footer.
struct OnboardingPage<Content: View>: View {
    let button: String
    var isEnabled = true
    var centred = false
    /// Small print under the button (the welcome page's legal line).
    var footer: Text?
    let action: () -> Void
    @ViewBuilder var content: Content
    @Environment(\.onboardingDot) private var dot

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        content
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.lg)
                    .frame(maxWidth: .infinity)
                    // Short pages float in the middle when `centred`; long ones (large text) scroll.
                    .frame(minHeight: centred ? proxy.size.height : 0)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            VStack(spacing: Theme.Spacing.sm) {
                if let dot {
                    ProgressDots(count: OnboardingConfig.dotCount, current: dot)
                }
                PrimaryButton(title: button, isEnabled: isEnabled, halo: true, action: action)
                    .padding(.horizontal, Theme.Size.onboardingButtonInset)
                if let footer {
                    footer
                        .font(Theme.Typeface.tiny.weight(.regular))
                        .foregroundStyle(Theme.secondary)
                        .tint(Theme.plum)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.Spacing.section)
                }
            }
            .padding(.bottom, Theme.Spacing.md)
        }
        .background(alignment: .bottom) { CloudFooter() }
    }
}
