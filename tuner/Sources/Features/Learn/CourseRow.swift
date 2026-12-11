import SwiftUI

/// A course under "Next steps": cover thumbnail, number, title, subtitle, and progress or a Pro
/// badge.
struct CourseRow: View {
    let progress: CourseProgress
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                Image(progress.course.cover)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Theme.Size.thumb * 1.5, height: Theme.Size.thumb * 1.5)
                    .clipShape(.rect(cornerRadius: Theme.Radius.small))
                    .overlay {
                        if isLocked {
                            RoundedRectangle(cornerRadius: Theme.Radius.small).fill(Theme.background.opacity(0.45))
                        }
                    }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Overline(text: "Course \(progress.course.id)", color: Theme.accent)
                        if isLocked { ProBadge() }
                    }
                    Text(progress.course.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(progress.course.subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if progress.isStarted {
                        ProgressView(value: progress.fraction)
                            .tint(Theme.accent)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.caption.weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(isLocked ? "Opens the plans" : "Opens the course")
        .accessibilityIdentifier("course-\(progress.course.id)")
    }
}
