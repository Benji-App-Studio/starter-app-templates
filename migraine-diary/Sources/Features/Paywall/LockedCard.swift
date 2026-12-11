import SwiftUI

/// Stands in for a Plus insight: what it would show, and the way to unlock it.
struct LockedCard: View {
    let title: String
    let detail: String
    var symbol = "lock.fill"

    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 0)
                Image(systemName: symbol)
                    .foregroundStyle(Theme.warm)
                    .accessibilityHidden(true)
            }
            Text(detail)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                model.showUpgrade()
            } label: {
                Text("Unlock with Plus")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.onWarm)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.warm, in: .capsule)
            }
            .buttonStyle(PressStyle())
        }
        .card()
    }
}
