import SwiftData
import SwiftUI

/// A course, laid out like the reference: the cover runs under the status bar and fades into the
/// page with the course name centred on it, three progress pills and Resume; then every chapter
/// with its lessons as cards, and a way into the next course at the end.
struct CourseDetailView: View {
    let course: Course
    let onPlay: (LessonLaunch) -> Void
    /// Opens the next course (or the plans if it is locked).
    var onNextCourse: ((Course) -> Void)?

    @Query private var completions: [LessonCompletion]

    private var progress: CourseProgress {
        CourseProgress(course: course, stars: Progress.lessonStars(completions))
    }

    private var nextCourse: Course? {
        CourseLibrary.all.first { $0.id == course.id + 1 }
    }

    var body: some View {
        let progress = progress
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                header(progress)
                ForEach(course.chapters) { chapter in
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text("Chapter \(chapter.number)")
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ember)
                            Text(chapter.title)
                                .font(Theme.Typeface.title2)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)
                        }
                        ForEach(chapter.lessons) { lesson in
                            LessonRow(lesson: lesson, stars: progress.stars[lesson.id],
                                      isNext: !progress.isFinished && progress.nextLesson?.lesson.id == lesson.id) {
                                onPlay(LessonLaunch(course: course, chapter: chapter, lesson: lesson))
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                if let nextCourse, let onNextCourse {
                    nextCourseBlock(nextCourse, open: onNextCourse)
                }
            }
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(.container, edges: .top)
        .topScrim()
        .background(Theme.background)
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func header(_ progress: CourseProgress) -> some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text("Course \(course.id)")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ember)
                Text(course.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(course.subtitle)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: Theme.Spacing.xs) {
                pill("\(Int((progress.fraction * 100).rounded()))%", symbol: "checkmark.circle", color: Theme.success, label: "done")
                pill("\(progress.starsEarned)/\(course.maxStars)", symbol: "star.fill", color: Theme.gold, label: "stars")
                pill("\(progress.lessonsDone)/\(course.lessons.count)", symbol: "music.note.list", color: Theme.accent, label: "lessons")
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            if let next = progress.nextLesson {
                Button {
                    onPlay(LessonLaunch(course: course, chapter: next.chapter, lesson: next.lesson))
                } label: {
                    Label(progress.isStarted ? (progress.isFinished ? "Play again" : "Resume") : "Start course", systemImage: "play.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.xl)
                        .frame(minHeight: Theme.Size.primaryButton - Theme.Spacing.xs)
                        .background(Theme.accent, in: .capsule)
                        .neonGlow(Theme.accent, radius: Theme.glowRadius / 2)
                }
                .buttonStyle(PrimaryPressStyle())
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .accessibilityIdentifier("course-resume")
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Size.courseArt * 0.75)
        .frame(maxWidth: .infinity)
        .background(alignment: .top) {
            Image(course.cover)
                .resizable()
                .scaledToFill()
                .frame(height: Theme.Size.courseArt * 1.6)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay {
                    LinearGradient(stops: [
                        .init(color: Theme.background.opacity(0.3), location: 0),
                        .init(color: Theme.background.opacity(0.2), location: 0.35),
                        .init(color: Theme.background.opacity(0.85), location: 0.75),
                        .init(color: Theme.background, location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }
                .accessibilityHidden(true)
        }
    }

    private func pill(_ value: String, symbol: String, color: Color, label: String) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol)
                .foregroundStyle(color)
            Text(value)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
        }
        .font(Theme.Typeface.caption.weight(.bold))
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(minHeight: Theme.Spacing.section)
        .background(Theme.surface.opacity(0.9), in: .capsule)
        .overlay(Capsule().stroke(color.opacity(0.35), lineWidth: Theme.Stroke.hairline))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(label)")
    }

    private func nextCourseBlock(_ next: Course, open: @escaping (Course) -> Void) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("Next: Course \(next.id)")
                .font(Theme.Typeface.caption.weight(.bold))
                .foregroundStyle(Theme.success)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.successSoft, in: .capsule)
            Text(next.title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button { open(next) } label: {
                Label("Enter Course \(next.id)", systemImage: "play.fill")
                    .labelStyle(TrailingIconLabelStyle())
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.success)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton - Theme.Spacing.xs)
                    .overlay(Capsule().stroke(Theme.success, lineWidth: Theme.Stroke.selected))
                    .contentShape(.capsule)
            }
            .buttonStyle(PrimaryPressStyle())
            .dynamicTypeSize(...Theme.denseTypeLimit)
                .accessibilityIdentifier("course-next")
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.lg)
    }
}
