import SwiftUI

/// Biscuit with a heading and a line, for lists with nothing in them yet.
struct EmptyState: View {
    let pose: MascotPose
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Mascot(pose: pose, size: Theme.Size.smallArt, moves: true)
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text(message)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                LinkButton(title: actionTitle, color: Theme.accent, action: action)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
    }
}
