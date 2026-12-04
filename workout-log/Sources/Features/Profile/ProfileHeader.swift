import SwiftUI

/// The top of Profile: the avatar (ringed for Pro), the name with an edit pencil, the plan, and the
/// level with its XP bar.
struct ProfileHeader: View {
    let name: String
    let avatarAsset: String
    let isPro: Bool
    let showsRing: Bool
    let xp: Int
    let onAvatar: () -> Void
    let onName: () -> Void

    var body: some View {
        let level = ProgressMath.level(forXP: xp)
        VStack(spacing: Theme.Spacing.md) {
            Button(action: onAvatar) {
                Image(avatarAsset)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Theme.Size.profileAvatar, height: Theme.Size.profileAvatar, alignment: .top)
                    .clipShape(.circle)
                    .padding(Theme.Size.profileRing)
                    .overlay {
                        Circle().strokeBorder(showsRing ? Theme.gold : Theme.hairline, lineWidth: Theme.Size.profileRing)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "pencil")
                            .font(Theme.Icon.cell)
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                            .background(Theme.accent, in: .circle)
                    }
            }
            .buttonStyle(CardPressStyle())
            .accessibilityLabel("Change avatar")
            Button(action: onName) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(name)
                        .font(Theme.Typeface.masthead)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.label)
                    Image(systemName: "pencil.line")
                        .font(Theme.Icon.cell)
                        .foregroundStyle(Theme.muted)
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Name, \(name)")
            .accessibilityHint("Edits your name")
            Text(isPro ? "Pro" : "Free plan")
                .font(Theme.Typeface.heading)
                .foregroundStyle(isPro ? Theme.gold : Theme.muted)
            VStack(spacing: Theme.Spacing.xxs) {
                HStack {
                    Text("Level \(level)")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Spacer()
                    Text("\(xp.formatted()) XP")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText())
                }
                FillBar(value: ProgressMath.levelProgress(forXP: xp), tint: Theme.select, height: Theme.Size.xpBar)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Level \(level), \(xp) XP, \(Int((ProgressMath.levelProgress(forXP: xp) * 100).rounded())) percent to level \(level + 1)")
        }
        .frame(maxWidth: .infinity)
    }
}
