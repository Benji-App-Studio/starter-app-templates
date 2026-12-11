import SwiftUI

/// A lesson in a chapter: its number (a check once done), the title and its best stars.
struct LessonRow: View {
    let lesson: Lesson
    let stars: Int?
    let isNext: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(stars != nil ? Theme.success : (isNext ? Theme.accent : Theme.well))
                    if stars != nil {
                        Image(systemName: "checkmark")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onSuccess)
                    } else {
                        Text("\(lesson.number)")
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .foregroundStyle(isNext ? Theme.onAccent : Theme.ink)
                    }
                }
                .frame(width: Theme.Size.lessonIcon * 0.8, height: Theme.Size.lessonIcon * 0.8)
                .neonGlow(Theme.accent, radius: Theme.glowRadius / 2, isOn: isNext)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Lesson \(lesson.number)")
                        .font(Theme.Typeface.small.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                    Text(lesson.title)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: Theme.Spacing.xs)
                StarsRow(earned: stars ?? 0)
            }
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("lesson-\(lesson.id)")
    }
}
