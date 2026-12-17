import SwiftUI

/// A lesson in a chapter as its own card, like the reference: a square icon, "Lesson n" and the
/// title, its best stars at the top right. Done lessons tint green; the next one to play gets a
/// cyan border and an arrow.
struct LessonRow: View {
    let lesson: Lesson
    let stars: Int?
    let isNext: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    private var isDone: Bool { stars != nil }

    var body: some View {
        // At accessibility sizes the icon, words and stars stack so the title keeps the full width.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
        Button(action: action) {
            layout {
                ZStack {
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .fill(isDone ? Theme.successSoft : Theme.well)
                    Image(systemName: isDone ? "checkmark" : (isNext ? "play.fill" : "music.note"))
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(isDone ? Theme.success : (isNext ? Theme.accent : Theme.muted))
                }
                .frame(width: Theme.Size.lessonIcon, height: Theme.Size.lessonIcon)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lesson \(lesson.number)")
                        .font(Theme.Typeface.small.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                    Text(lesson.title)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.xs) }
                VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: Theme.Spacing.xs) {
                    StarsRow(earned: stars ?? 0, size: Theme.Typeface.small)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    if isNext {
                        Image(systemName: "arrow.right")
                            .font(Theme.Typeface.caption.weight(.heavy))
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: Theme.Spacing.xl, height: Theme.Spacing.xl)
                            .background(Theme.accent, in: .circle)
                            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    }
                }
            }
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
            .background(isNext ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .stroke(isNext ? Theme.accent.opacity(0.7) : Theme.hairline,
                            lineWidth: isNext ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("lesson-\(lesson.id)")
    }
}
