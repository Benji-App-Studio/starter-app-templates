import SwiftUI

/// One lesson. Reading it to the end marks it read.
struct LessonView: View {
    let lesson: Lesson
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ReadingBody(title: lesson.title, minutes: lesson.minutes, paragraphs: lesson.paragraphs,
                            action: lesson.action)
                Color.clear
                    .frame(height: 1)
                    .onAppear { model.doneLessons.insert(lesson.id) }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.xl)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: model.doneLessons.contains(lesson.id)) { old, new in !old && new }
    }
}
