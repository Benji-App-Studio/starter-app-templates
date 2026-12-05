import SwiftUI

/// "1. Why dogs bark · 3 min · Reading", with a tick, a lock or an arrow.
struct LessonRow: View {
    let number: Int
    let lesson: Lesson
    let state: LessonRowState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text("\(number)")
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(state == .done ? Theme.onMint : Theme.ink)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(state == .done ? Theme.mint : Theme.well, in: .circle)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(lesson.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(state == .locked || state == .pro ? Theme.muted : Theme.ink)
                    Text("\(lesson.minutes) min · \(lesson.checklist == nil ? "Reading" : "Checklist")")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: symbol)
                    .foregroundStyle(state == .next ? Theme.accent : Theme.muted)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(value)
    }

    private var symbol: String {
        switch state {
        case .done: "checkmark.circle.fill"
        case .next: "chevron.right"
        case .locked: "lock.fill"
        case .pro: "crown.fill"
        }
    }

    private var value: String {
        switch state {
        case .done: "Done"
        case .next: "Ready"
        case .locked: "Opens after the previous lesson"
        case .pro: "Included with a subscription"
        }
    }
}
