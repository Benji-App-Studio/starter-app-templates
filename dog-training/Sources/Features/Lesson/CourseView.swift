import SwiftData
import SwiftUI

/// A course: Biscuit on the course colour, what it covers, who wrote it, and the lessons in order.
/// Lessons open one after another ("the previous lesson is waiting"); paid courses open the plans.
struct CourseView: View {
    let courseID: String

    @Environment(AppModel.self) private var model
    @Query private var records: [LessonRecord]
    @State private var reading: Lesson?
    @State private var notice: Notice?
    @State private var lockedTaps = 0

    private var course: Course? { Library.course(courseID) }
    private var done: Set<String> { Set(records.map(\.lessonID)) }

    var body: some View {
        if let course {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ArtTile(pose: course.pose, fill: course.kind.fill, size: Theme.Size.heroArt)
                        .frame(maxWidth: .infinity)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(course.kind.title.uppercased())
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.accent)
                        Text(course.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(course.summary)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.muted)
                        Text("\(course.lessons.count) lessons · \(course.minutes) min")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    AuthorCard()
                    VStack(spacing: Theme.Spacing.sm) {
                        ForEach(Array(course.lessons.enumerated()), id: \.element.id) { index, lesson in
                            LessonRow(number: index + 1, lesson: lesson, state: state(of: index, in: course)) {
                                open(index, in: course)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .navigationTitle(course.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { FavoriteButton(id: course.id) }
            }
            .fullScreenCover(item: $reading) { lesson in
                LessonReader(course: course, lesson: lesson)
            }
            .noticeAlert($notice)
            .sensoryFeedback(.warning, trigger: lockedTaps)
        }
    }

    private func state(of index: Int, in course: Course) -> LessonRowState {
        let lesson = course.lessons[index]
        if done.contains(lesson.id) { return .done }
        if !course.isFree && !model.entitled { return .pro }
        let previousDone = index == 0 || done.contains(course.lessons[index - 1].id)
        return previousDone ? .next : .locked
    }

    private func open(_ index: Int, in course: Course) {
        switch state(of: index, in: course) {
        case .done, .next:
            reading = course.lessons[index]
        case .pro:
            lockedTaps += 1
            model.presentPaywall()
        case .locked:
            lockedTaps += 1
            notice = Notice(title: "The previous lesson is waiting", message: "Lessons build on each other, so they open in order.")
        }
    }
}
