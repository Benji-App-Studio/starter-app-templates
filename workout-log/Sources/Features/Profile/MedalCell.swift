import SwiftUI

/// One medal in the grid: lit and gold when earned, a dim outline with progress when not.
struct MedalCell: View {
    let medal: Medal

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: medal.symbol)
                .font(Theme.Icon.large)
                .foregroundStyle(medal.isEarned ? Theme.onAccent : Theme.muted)
                .frame(width: Theme.Size.profileMedal, height: Theme.Size.profileMedal)
                .background(medal.isEarned ? Theme.gold : Theme.raised, in: .circle)
                .overlay {
                    // The rim of a weight plate.
                    Circle()
                        .inset(by: Theme.Spacing.xxs)
                        .strokeBorder(medal.isEarned ? Theme.onAccent.opacity(Theme.Opacity.tint) : Theme.hairline, lineWidth: Theme.Size.selectBorder)
                }
            Text(medal.title)
                .font(Theme.Typeface.label)
                .foregroundStyle(medal.isEarned ? Theme.ink : Theme.muted)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text(medal.isEarned ? medal.detail : "\(min(medal.progress, medal.target).formatted()) / \(medal.target.formatted())")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .opacity(medal.isEarned ? 1 : Theme.Opacity.disabled)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(medal.title), \(medal.detail). \(medal.isEarned ? "Earned" : "\(medal.progress) of \(medal.target)")")
    }
}
