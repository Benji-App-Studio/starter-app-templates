import SwiftUI

/// A course as a photo card, like the reference: the cover fills the card, a dark fade carries
/// COURSE n, the title and one line, and a pill shows lessons done. The course to do now gets a
/// glowing border; locked courses dim their photo and show PRO.
struct CourseCard: View {
    let progress: CourseProgress
    var isCurrent = false
    var isLocked = false
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // At accessibility sizes the pill drops under the words so the title keeps the full width.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .bottom, spacing: Theme.Spacing.sm))
        Button(action: action) {
            layout {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Overline(text: "Course \(progress.course.id)", color: Theme.ember)
                    Text(progress.course.title)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(progress.course.subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.ink.opacity(0.72))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.xs) }
                if isLocked {
                    ProBadge()
                } else {
                    Text("\(progress.lessonsDone)/\(progress.course.lessons.count)")
                        .font(Theme.Typeface.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(progress.isStarted ? Theme.onSuccess : Theme.success)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 2)
                        .background(progress.isStarted ? Theme.success : Theme.successSoft, in: .capsule)
                        .overlay(Capsule().stroke(Theme.success.opacity(0.6), lineWidth: Theme.Stroke.hairline))
                }
            }
            .padding(Theme.Spacing.md)
            // The text sets the height when it grows, so it never runs off the photo.
            .frame(maxWidth: .infinity, minHeight: Theme.Size.courseCard, alignment: .bottomLeading)
            .background {
                Image(progress.course.cover)
                    .resizable()
                    .scaledToFill()
                    .saturation(isLocked ? 0.4 : 1)
                    .overlay {
                        LinearGradient(stops: [
                            .init(color: .clear, location: 0.25),
                            .init(color: Theme.background.opacity(0.65), location: 0.6),
                            .init(color: Theme.background.opacity(0.95), location: 1),
                        ], startPoint: .top, endPoint: .bottom)
                    }
                    .accessibilityHidden(true)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .stroke(isCurrent ? Theme.success.opacity(0.7) : Theme.hairline,
                            lineWidth: isCurrent ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .neonGlow(Theme.success, radius: Theme.glowRadius / 2, isOn: isCurrent)
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(isLocked ? "Opens the plans" : "Opens the course")
        .accessibilityIdentifier("course-\(progress.course.id)")
    }
}
