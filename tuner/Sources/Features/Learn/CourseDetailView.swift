import SwiftData
import SwiftUI

/// A course: cover, how far you are (percent, stars, lessons), Resume, and every chapter with its
/// lessons and stars.
struct CourseDetailView: View {
    let course: Course
    let onPlay: (LessonLaunch) -> Void

    @Query private var completions: [LessonCompletion]

    private var progress: CourseProgress {
        CourseProgress(course: course, stars: Progress.lessonStars(completions))
    }

    var body: some View {
        let progress = progress
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Image(course.cover)
                    .resizable()
                    .scaledToFill()
                    .frame(height: Theme.Size.courseArt * 1.2)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Overline(text: "Course \(course.id)", color: Theme.accent)
                    Text(course.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(course.subtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                HStack(spacing: Theme.Spacing.sm) {
                    stat("\(Int((progress.fraction * 100).rounded()))%", "done", symbol: "chart.pie.fill", color: Theme.accent)
                    stat("\(progress.starsEarned)/\(course.maxStars)", "stars", symbol: "star.fill", color: Theme.gold)
                    stat("\(progress.lessonsDone)/\(course.lessons.count)", "lessons", symbol: "checkmark.circle.fill", color: Theme.success)
                }
                if let next = progress.nextLesson {
                    PrimaryButton(title: progress.isStarted ? (progress.isFinished ? "Play again" : "Resume") : "Start course",
                                  systemImage: "play.fill") {
                        onPlay(LessonLaunch(course: course, chapter: next.chapter, lesson: next.lesson))
                    }
                    .accessibilityIdentifier("course-resume")
                }
                ForEach(course.chapters) { chapter in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Overline(text: "Chapter \(chapter.number)")
                        Text(chapter.title)
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                        VStack(spacing: 0) {
                            ForEach(chapter.lessons) { lesson in
                                LessonRow(lesson: lesson, stars: progress.stars[lesson.id],
                                          isNext: !progress.isFinished && progress.nextLesson?.lesson.id == lesson.id) {
                                    onPlay(LessonLaunch(course: course, chapter: chapter, lesson: lesson))
                                }
                            }
                        }
                        .card(padding: Theme.Spacing.sm)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationTitle("Course \(course.id)")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func stat(_ value: String, _ label: String, symbol: String, color: Color) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol)
                .foregroundStyle(color)
            Text(value)
                .font(Theme.Typeface.headline.monospacedDigit())
                .foregroundStyle(Theme.ink)
            Text(label)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
