import SwiftUI

/// A course as a full-width colour tile (the Troubleshooting list): a thin progress bar, the lesson
/// count and the title on the left, Biscuit on the right, and the heart in the corner. Text and art
/// sit in their own columns, so they never overlap.
struct CourseWideCard: View {
    let course: Course
    let done: Int
    var isLocked = false

    private var isComplete: Bool { done == course.lessons.count }
    private var fill: Color { TilePalette.color(at: Library.courses.firstIndex { $0.id == course.id } ?? 0) }

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                if done > 0 && !isComplete {
                    ProgressBar(value: Double(done) / Double(max(course.lessons.count, 1)), fill: .white,
                                track: .white.opacity(0.25), height: Theme.Size.loaderBar)
                        .frame(width: Theme.Size.wideTileBar)
                }
                HStack(spacing: Theme.Spacing.xxs) {
                    if isLocked {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(Theme.sun)
                            .accessibilityHidden(true)
                    }
                    Text(isComplete ? "Completed" : course.lessons.count == 1 ? "1 lesson" : "\(course.lessons.count) lessons")
                }
                .font(Theme.Typeface.small.weight(.semibold))
                .foregroundStyle(.white)
                Text(course.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Theme.Spacing.md)
            Mascot(pose: course.pose, size: Theme.Size.wideTileArt)
                // Starts below the heart disc in the top corner, so it never sits on Biscuit.
                .padding(.top, Theme.Size.heartDisc + Theme.Spacing.xs)
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xs)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.wideTile)
        .background(fill, in: .rect(cornerRadius: Theme.Radius.row))
        .overlay(alignment: .topTrailing) {
            FavoriteButton(id: course.id, onTile: true)
                .padding(Theme.Spacing.xxs)
        }
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .favoriteAction(id: course.id, label: course.title, value: accessibilityValue)
    }

    private var accessibilityValue: String {
        let progress = isComplete ? "Completed" : done == 0 ? "Not started" : "\(done) of \(course.lessons.count) lessons done"
        return isLocked ? "\(progress), included with a subscription" : progress
    }
}
