import SwiftUI

/// A course on the rails and in the grids, with how far along it is.
struct CourseCard: View {
    let course: Course
    let done: Int
    var isLocked = false
    var width: CGFloat? = Theme.Size.tile

    private var progress: CourseProgress { CourseProgress(course: course, done: done) }

    var body: some View {
        LibraryTile(id: course.id, pose: course.pose, tint: .of(course), title: course.title, isLocked: isLocked, width: width) {
            Text(progress.title)
                .font(Theme.Typeface.small.weight(.medium))
                .foregroundStyle(progress.isComplete ? Theme.mint : Theme.muted)
            ProgressBar(value: progress.value, fill: progress.isComplete ? Theme.mint : Theme.accent, height: Theme.Size.loaderBar)
                .padding(.top, Theme.Spacing.xxs)
        }
        .favoriteAction(id: course.id, label: course.title, value: progress.spoken(isLocked: isLocked))
    }
}
