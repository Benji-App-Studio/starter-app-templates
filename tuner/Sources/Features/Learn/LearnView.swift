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
                        HStack(spacing: Theme.Spacing.xxs) {
                            Image("ArtFlame")
                                .resizable()
                                .scaledToFit()
                                .frame(width: Theme.Spacing.lg, height: Theme.Spacing.lg)
                                .saturation(streak > 0 ? 1 : 0)
                                .opacity(streak > 0 ? 1 : 0.6)
                            Text("\(streak)")
                                .font(Theme.Typeface.headline.monospacedDigit())
                                .foregroundStyle(streak > 0 ? Theme.ember : Theme.muted)
                                .contentTransition(.numericText(value: Double(streak)))
                        }
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.tapTarget - Theme.Spacing.xs)
                        .background(streak > 0 ? Theme.emberDeep : Theme.well, in: .capsule)
                        .overlay(Capsule().stroke(streak > 0 ? Theme.ember.opacity(0.4) : Theme.hairline, lineWidth: Theme.Stroke.hairline))
                        .dynamicTypeSize(...Theme.denseTypeLimit)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(streak) day streak")
                        .accessibilityIdentifier("learn-streak")
                    }
                    .padding(.top, Theme.Spacing.xs)
                    VStack(spacing: Theme.Spacing.md) {
                        let currentProgress = CourseProgress(course: current, stars: stars)
                        CourseCard(progress: currentProgress, isCurrent: true) { path.append(current.id) }
                        Button { start(current, stars: stars) } label: {
                            Label(currentProgress.isStarted ? (currentProgress.isFinished ? "Play again" : "Resume course") : "Start course",
                                  systemImage: "play.fill")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, Theme.Spacing.xl)
                                .frame(minHeight: Theme.Size.primaryButton - Theme.Spacing.xs)
                                .background(Theme.accent, in: .capsule)
                                .neonGlow(Theme.accent, radius: Theme.glowRadius / 2)
                        }
                        .buttonStyle(PrimaryPressStyle())
                        .dynamicTypeSize(...Theme.denseTypeLimit)
                .accessibilityIdentifier("learn-start")
                    }
                    Text("Next steps")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .padding(.top, Theme.Spacing.xs)
                        .accessibilityAddTraits(.isHeader)
                    VStack(spacing: Theme.Spacing.md) {
                        ForEach(CourseLibrary.all.filter { $0.id != current.id }) { course in
                            CourseCard(progress: CourseProgress(course: course, stars: stars), isLocked: !model.canOpen(course)) {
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
                    CourseDetailView(course: course, onPlay: { launch = $0 }, onNextCourse: { next in
                        if model.canOpen(next) { path.append(next.id) } else { model.presentPaywall() }
                    })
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
