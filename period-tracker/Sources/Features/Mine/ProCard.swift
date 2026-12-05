import SwiftUI

/// The Pro nudge on Mine.
struct ProCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("\(AppConfig.name) Pro")
                        .font(Theme.Typeface.headline)
                    Text("Every routine and the cycle report you can share with your doctor.")
                        .font(Theme.Typeface.caption)
                        .multilineTextAlignment(.leading)
                }
                .foregroundStyle(Theme.onAccent)
                Spacer(minLength: 0)
                Mascot(pose: .gift, size: Theme.Size.smallArt)
            }
            .card(fill: Theme.accent)
        }
        .buttonStyle(PressStyle())
    }
}
