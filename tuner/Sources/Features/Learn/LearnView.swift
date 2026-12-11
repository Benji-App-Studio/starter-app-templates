import SwiftData
import SwiftUI

/// The Learn tab: the practice streak, the course to do now as a big card, then the other courses
/// under "Next steps". Courses 2 to 6 are Pro.
struct LearnView: View {
    @Environment(AppModel.self) private var model
    @Query private var completions: [LessonCompletion]
    @Query private var results: [GameResult]
    @State private var path: [Int] = []
    @State private var launch: LessonLaunch?

    private var stars: [String: Int] { Progress.lessonStars(completions) }

    /// The started, unfinished course the person can open; else the first unfinished one; else 1.
    private var current: Course {
        let open = CourseLibrary.all.filter { model.canOpen($0) }
        let progress = open.map { CourseProgress(course: $0, stars: stars) }
        return progress.first { $0.isStarted && !$0.isFinished }?.course
            ?? progress.first { !$0.isFinished }?.course
            ?? CourseLibrary.basics
    }

    var body: some View {
        let stars = stars
        let current = current
        let streak = Progress.streak(days: Progress.practiceDays(completions, results))
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    HStack {
                        Text("Learn")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Label("\(streak)", systemImage: "flame.fill")
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .foregroundStyle(streak > 0 ? Theme.ember : Theme.muted)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.tapTarget - Theme.Spacing.xs)
                            .background(streak > 0 ? Theme.emberDeep : Theme.well, in: .capsule)
                            .accessibilityLabel("\(streak) day streak")
                            .accessibilityIdentifier("learn-streak")
                    }
                    .padding(.top, Theme.Spacing.xs)
                    CourseHeroCard(progress: CourseProgress(course: current, stars: stars),
                                   onOpen: { path.append(current.id) },
                                   onStart: { start(current, stars: stars) })
                    Text("Next steps")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    VStack(spacing: Theme.Spacing.sm) {
                        ForEach(CourseLibrary.all.filter { $0.id != current.id }) { course in
                            CourseRow(progress: CourseProgress(course: course, stars: stars), isLocked: !model.canOpen(course)) {
                                if model.canOpen(course) { path.append(course.id) } else { model.presentPaywall() }
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Int.self) { id in
                if let course = CourseLibrary.course(id: id) {
                    CourseDetailView(course: course) { launch = $0 }
                }
            }
        }
        .fullScreenCover(item: $launch) { item in
            LessonPlayerView(course: item.course, chapter: item.chapter, lesson: item.lesson) { launch = nil }
        }
    }

    private func start(_ course: Course, stars: [String: Int]) {
        guard let next = CourseProgress(course: course, stars: stars).nextLesson else { return }
        launch = LessonLaunch(course: course, chapter: next.chapter, lesson: next.lesson)
    }
}
