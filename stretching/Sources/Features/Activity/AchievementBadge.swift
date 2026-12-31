import SwiftUI

/// One achievement: a symbol on a small woven patch, its name, and the date or what it takes. Locked ones are
/// muted, with the requirement as the caption.
struct AchievementBadge: View {
    let kind: AchievementKind
    let isEarned: Bool
    let date: Date?

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: kind.symbol)
                .font(.title2)
                .foregroundStyle(isEarned ? .white : Theme.muted)
                .frame(width: 64, height: 56)
                .background {
                    WovenMat(stripes: [MatStripe(color: isEarned ? kind.thread : Theme.well, weight: 1)])
                }
            Text(kind.title)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(isEarned ? Theme.ink : Theme.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2, reservesSpace: true)
            Text(date.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? kind.detail)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .lineLimit(3, reservesSpace: true)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .animation(Motion.value, value: isEarned)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(kind.title), \(isEarned ? "earned" : "locked, \(kind.detail)")")
    }
}
