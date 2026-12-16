import SwiftData
import SwiftUI

/// A course: Biscuit full bleed on the course colour, then a white sheet with what it covers, who
/// wrote it, and the lessons in order.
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
                VStack(spacing: -Theme.Radius.card) {
                    hero(course)
                    sheet(course)
                }
            }
            .scrollIndicators(.hidden)
            .background(Theme.surface)
            .navigationTitle(course.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .toolbar {
                // The hero carries the course, so the bar shows no title over it.
                ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1) }
                ToolbarItem(placement: .topBarTrailing) { FavoriteButton(id: course.id) }
            }
            .fullScreenCover(item: $reading) { lesson in
                LessonReader(course: course, lesson: lesson)
            }
            .noticeAlert($notice)
            .sensoryFeedback(.warning, trigger: lockedTaps)
        }
    }

    /// Biscuit on the course colour, full bleed, running up under the status bar.
    private func hero(_ course: Course) -> some View {
        Mascot(pose: course.pose, size: Theme.Size.courseHeroArt)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.courseHero)
            .padding(.bottom, Theme.Radius.card)
            .background(alignment: .bottom) {
                course.kind.fill.padding(.top, -Theme.Size.courseHero)
            }
    }

    /// The white sheet with rounded top corners that overlaps the hero.
    private func sheet(_ course: Course) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(course.kind.title.uppercased())
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.accent)
                Text(course.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(course.summary)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Label("\(course.lessons.count) lessons · \(course.minutes) min", systemImage: "clock")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, Theme.Spacing.xxs)
            }
            AuthorCard()
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.hairline)
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(Array(course.lessons.enumerated()), id: \.element.id) { index, lesson in
                    LessonRow(number: index + 1, lesson: lesson, state: state(of: index, in: course)) {
                        open(index, in: course)
                    }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.section)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.card,
                                                              topTrailingRadius: Theme.Radius.card))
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
            notice = Notice(title: "The previous lesson is waiting", message: "Lessons build on each other, so they open in order.", pose: .reading)
        }
    }
}
