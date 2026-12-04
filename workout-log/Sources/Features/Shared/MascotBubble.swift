import SwiftUI

/// The top of every question page: small Kip on the left, the question in a speech bubble.
struct MascotBubble: View {
    let text: String
    var pose: MascotPose = .think

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            Mascot(pose: pose, size: Theme.Size.mascotSmall)
            SpeechBubble(text: text)
                .contentTransition(.opacity)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
