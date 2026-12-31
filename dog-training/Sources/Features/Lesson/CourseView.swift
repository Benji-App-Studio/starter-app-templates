import SwiftData
import SwiftUI

/// A course: Biscuit in his scene, then a sheet with what it covers, the lessons in order and who wrote
/// it. Lessons open one after another; paid courses open the plans.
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
            SceneSheet(pose: course.pose) {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(course.kind.title)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                        Text(course.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(course.summary)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.muted)
                        Label("\(CourseProgress(course: course, done: doneCount(in: course)).title) · \(course.minutes) min", systemImage: "clock")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .padding(.top, Theme.Spacing.xxs)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: 0) {
                        ForEach(Array(course.lessons.enumerated()), id: \.element.id) { index, lesson in
                            if index > 0 {
                                Divider().overlay(Theme.hairline).padding(.leading, Theme.Size.lessonDisc + Theme.Spacing.md)
                            }
                            LessonRow(number: index + 1, lesson: lesson, state: state(of: index, in: course)) {
                                open(index, in: course)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                    AuthorCard()
                }
            }
            .scenePageBar(title: course.title, favoriteID: course.id)
            .fullScreenCover(item: $reading) { lesson in
                LessonReader(course: course, lesson: lesson)
            }
            .noticeAlert($notice)
            .sensoryFeedback(.warning, trigger: lockedTaps)
        }
    }

    private func doneCount(in course: Course) -> Int {
        course.lessons.filter { done.contains($0.id) }.count
    }

    private func state(of index: Int, in course: Course) -> LessonRowState {
        if done.contains(course.lessons[index].id) { return .done }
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
            notice = Notice(title: "The previous lesson is waiting", message: "Lessons build on each other, so they open in order.", pose: .reading)
        }
    }
}
