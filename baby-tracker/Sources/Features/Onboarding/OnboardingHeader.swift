import SwiftUI

extension EnvironmentValues {
    /// Set by `OnboardingView` on question steps; `QuestionLayout` shows a back chevron when present.
    @Entry var onboardingBack: (() -> Void)? = nil
}

/// The opaque strip across the top of an onboarding screen: it runs up under the status bar so content
/// scrolling beneath never shows through, and holds the thin back chevron on question steps.
struct OnboardingHeader: View {
    var back: (() -> Void)?

    var body: some View {
        HStack {
            if let back {
                Button(action: back) {
                    Label("Back", systemImage: "chevron.left")
                        .labelStyle(.iconOnly)
                        .font(.title2.weight(.regular))
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        .contentShape(.rect)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: back == nil ? Theme.Spacing.xs : Theme.Size.minTap)
        .padding(.horizontal, Theme.Spacing.xs)
        .frame(maxWidth: .infinity)
        .background(Theme.background.ignoresSafeArea(edges: .top))
    }
}
