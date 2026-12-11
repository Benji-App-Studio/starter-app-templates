import SwiftUI

/// The big card at the top of Learn: the course to do now, its cover, progress and a Start or
/// Resume button.
struct CourseHeroCard: View {
    let progress: CourseProgress
    let onOpen: () -> Void
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onOpen) {
                Image(progress.course.cover)
                    .resizable()
                    .scaledToFill()
                    .frame(height: Theme.Size.courseArt)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .overlay(alignment: .bottomLeading) {
                        Text("\(progress.lessonsDone)/\(progress.course.lessons.count)")
                            .font(Theme.Typeface.caption.weight(.bold).monospacedDigit())
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.background.opacity(0.7), in: .capsule)
                            .padding(Theme.Spacing.sm)
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Overline(text: "Course \(progress.course.id)", color: Theme.accent)
                Text(progress.course.title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(progress.course.subtitle)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                ProgressView(value: progress.fraction)
                    .tint(Theme.accent)
                PrimaryButton(title: progress.isStarted ? (progress.isFinished ? "Play again" : "Resume") : "Start course",
                              systemImage: "play.fill", action: onStart)
                    .accessibilityIdentifier("learn-start")
            }
            .padding(Theme.Spacing.md)
        }
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(Theme.accent.opacity(0.35), lineWidth: Theme.Stroke.hairline))
        .neonGlow(Theme.accent, radius: Theme.glowRadius / 2)
    }
}
