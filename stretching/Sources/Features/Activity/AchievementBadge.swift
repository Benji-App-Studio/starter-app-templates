import SwiftUI

/// One achievement: a symbol in a circle, its name, and the date or what it takes. Locked ones are
/// muted, with the requirement as the caption.
struct AchievementBadge: View {
    let kind: AchievementKind
    let isEarned: Bool
    let date: Date?

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: isEarned ? kind.symbol : "lock.fill")
                .font(.title2)
                .foregroundStyle(isEarned ? Theme.onAccent : Theme.muted)
                .frame(width: 56, height: 56)
                .background(isEarned ? Theme.accent : Theme.well, in: .circle)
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
