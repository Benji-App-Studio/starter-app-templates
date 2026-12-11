import SwiftUI

/// What an empty tab shows: art, a line, and a button to get going.
struct EmptyState: View {
    let art: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ArtPlate(name: art, height: Theme.Size.stepArt)
            Text(title)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
            Text(message)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            if let actionTitle {
                PrimaryButton(title: actionTitle, action: action)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
