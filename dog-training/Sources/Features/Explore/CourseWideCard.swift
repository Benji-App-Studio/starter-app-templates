import SwiftUI

/// A course as a full-width card (the Troubleshooting list): the words on the left, Biscuit in his window
/// on the right with the heart in its corner.
struct CourseWideCard: View {
    let course: Course
    let done: Int
    var isLocked = false

    private var progress: CourseProgress { CourseProgress(course: course, done: done) }

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(course.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                HStack(spacing: Theme.Spacing.xs) {
                    if isLocked { ProCrown() }
                    Text(progress.title)
                        .font(Theme.Typeface.caption.weight(.medium))
                        .foregroundStyle(progress.isComplete ? Theme.mint : Theme.muted)
                }
                if done > 0 {
                    ProgressBar(value: progress.value, fill: progress.isComplete ? Theme.mint : Theme.accent, height: Theme.Size.loaderBar)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            ArtWindow(pose: course.pose, tint: .of(course), size: Theme.Size.wideTileArt, floor: 0.86)
                .frame(width: Theme.Size.wideTile)
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.wideTile)
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .overlay(alignment: .topTrailing) {
            FavoriteButton(id: course.id, onTile: true)
                .padding(Theme.Spacing.xxs)
        }
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .favoriteAction(id: course.id, label: course.title, value: progress.spoken(isLocked: isLocked))
    }
}
