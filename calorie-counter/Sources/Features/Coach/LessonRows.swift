import SwiftUI

/// The lesson for today, with Berry pointing at it.
struct NextLessonCard: View {
    let lesson: Lesson
    let read: Int
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            TextFitStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(read == 0 ? "Your first lesson" : "Next lesson")
                        .font(Theme.Typeface.calloutStrong)
                        .foregroundStyle(Theme.body)
                    Text(lesson.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Label(isLocked ? "Premium" : "2 minutes", systemImage: isLocked ? "lock.fill" : "book.fill")
                        .font(Theme.Typeface.calloutStrong)
                        .foregroundStyle(Theme.onButton)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 40)
                        .background(Theme.button, in: .capsule)
                        .padding(.top, Theme.Spacing.xs)
                }
                .multilineTextAlignment(.leading)
                .padding(.vertical, Theme.Spacing.lg)
                Spacer(minLength: 0)
                BerryView(mood: .wave, height: 150).padding(.bottom, Theme.Spacing.sm)
            }
            .padding(.leading, Theme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { TableCloth(scalloped: false) }
            .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
        }
        .buttonStyle(.press)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// One lesson in the list.
struct LessonRow: View {
    let lesson: Lesson
    let isRead: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: lesson.topic.symbol)
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(Theme.accentInk)
                    .frame(width: 32)
                VStack(alignment: .leading, spacing: 1) {
                    Text(lesson.title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                    Text(lesson.topic.title).font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: isRead ? "checkmark.circle.fill" : isLocked ? "lock.fill" : "chevron.right")
                    .font(.system(.footnote, design: .rounded).weight(.bold))
                    .foregroundStyle(isRead ? Theme.leaf : Theme.muted)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: 62)
            .contentShape(.rect)
        }
        .buttonStyle(.press)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(isRead ? "Read" : isLocked ? "Premium" : "")
    }
}
