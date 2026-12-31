import SwiftUI

/// The top of every question page: small Kip on the left, the question in a speech bubble. In a page
/// turn Kip stands still and only the words change.
struct MascotBubble: View {
    let text: String
    var pose: MascotPose = .think

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            Mascot(pose: pose, size: Theme.Size.mascotSmall)
                .rackedStill()
            SpeechBubble(text: text)
                .racked()
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
