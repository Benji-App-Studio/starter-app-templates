import SwiftUI

/// One day of the week strip: the number in a ring (a tick once done) with "Day" under it.
struct DayChip: View {
    let number: Int
    let isSelected: Bool
    let isDone: Bool
    var isLocked = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                ZStack {
                    Circle().fill(isSelected ? Theme.accent : .clear)
                    Circle().strokeBorder(isSelected ? Theme.accent : Theme.muted.opacity(0.5), lineWidth: 1.5)
                    if isDone {
                        Image(systemName: "checkmark").font(.footnote.weight(.bold))
                    } else {
                        Text("\(number)").font(Theme.Typeface.headline)
                    }
                }
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .frame(width: 34, height: 34)
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.caption2)
                        .foregroundStyle(Theme.gold)
                        .frame(height: 13)
                } else {
                    Text("Day")
                        .font(.caption2)
                        .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                        .frame(height: 13)
                }
            }
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
            .background(isSelected ? Theme.surface : .clear, in: .capsule)
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Day \(number)\(isDone ? ", done" : "")\(isLocked ? ", PRO, locked" : "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
