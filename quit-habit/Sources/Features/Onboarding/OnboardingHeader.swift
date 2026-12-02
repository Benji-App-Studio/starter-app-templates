import SwiftUI

/// Back, and the steps drawn as a short trail: walked in green, the current marker in gold.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            IconButton(title: "Back", systemImage: "chevron.left", tint: Theme.ink, action: onBack)
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)

            TrailProgress(count: count, index: index)

            Color.clear
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
    }
}
