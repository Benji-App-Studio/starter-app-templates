import SwiftUI

/// The accent card at the top of Me: avatar, name and membership.
struct ProfileHeader: View {
    let name: String
    let avatar: String
    let isPro: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                ArtCircle(name: avatar, size: Theme.Size.avatar, tint: .peach)
                    .overlay { Circle().strokeBorder(Theme.onAccent.opacity(0.8), lineWidth: 2) }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(name)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.onAccent)
                    if isPro {
                        ProBadge(isLocked: false)
                    } else {
                        Text("Free plan").font(Theme.Typeface.caption).foregroundStyle(Theme.onAccent.opacity(0.85))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.onAccent)
                    .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edit your profile")
    }
}
