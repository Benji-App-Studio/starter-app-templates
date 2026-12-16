import SwiftUI

/// An empty list: Quill (asleep on a book unless told otherwise), a line on what to do, and the one
/// button that does it, as the reference shows its mascot on every empty page.
struct QuillEmptyState: View {
    var pose: MascotPose = .sleep
    let title: String
    let text: String
    var action: String?
    var onAction: () -> Void = {}

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                Mascot(pose: pose, size: Theme.Size.stepArt, breathes: true)
                Text(title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(text)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                if let action {
                    PrimaryButton(title: action, action: onAction)
                        .padding(.top, Theme.Spacing.xs)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.section)
            .padding(.vertical, Theme.Spacing.section)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
