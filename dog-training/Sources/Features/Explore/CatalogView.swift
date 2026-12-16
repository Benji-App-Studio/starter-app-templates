import SwiftData
import SwiftUI

/// "View all" for a kind of course: a two-column grid with All / Favorites / In progress /
/// Completed chips.
struct CatalogView: View {
    let kind: CourseKind

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var records: [LessonRecord]
    @State private var filter: CatalogFilter = .all

    private var progress: TrainingProgress {
        TrainingProgress(records: records, mastered: [], pledged: false)
    }

    private var courses: [Course] {
        Library.courses.filter { $0.kind == kind }.filter { course in
            switch filter {
            case .all: true
            case .favorites: model.favorites.contains(course.id)
            case .inProgress: progress.isStarted(course) && !progress.isDone(course)
            case .completed: progress.isDone(course)
            }
        }
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(CatalogFilter.allCases) { option in
                            Chip(title: option.title, isSelected: filter == option, look: .filter) { filter = option }
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
                if courses.isEmpty {
                    EmptyState(pose: .sleepy, title: "Nothing here yet", message: emptyMessage)
                } else if kind == .troubleshooting {
                    // Problems read as a list: one wide tile each, as in the reference.
                    LazyVStack(spacing: Theme.Spacing.sm) {
                        ForEach(courses) { course in
                            NavigationLink(value: Route.course(course.id)) {
                                CourseWideCard(course: course, done: progress.lessonsDone(in: course),
                                               isLocked: !course.isFree && !model.entitled)
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                } else {
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                        ForEach(courses) { course in
                            NavigationLink(value: Route.course(course.id)) {
                                CourseCard(course: course, done: progress.lessonsDone(in: course),
                                           isLocked: !course.isFree && !model.entitled, width: nil)
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.quick, value: filter)
        }
        .background(Theme.background)
        .navigationTitle(kind.title)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: filter)
    }

    private var emptyMessage: String {
        switch filter {
        case .favorites: "Tap the heart on a course to keep it here."
        case .inProgress: "Courses you've started show up here."
        case .completed: "Finished courses show up here."
        case .all: ""
        }
    }
}
