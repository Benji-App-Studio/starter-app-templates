import SwiftUI

/// A course on the rails and in the grids: a full-colour tile with Biscuit on top and the lesson
/// count, title and progress in white below, a heart on a white disc, and a crown when it needs a
/// subscription. Art and text sit in separate bands, so they never overlap.
struct CourseCard: View {
    let course: Course
    let done: Int
    var isLocked = false
    var width: CGFloat? = Theme.Size.tile

    private var isComplete: Bool { done == course.lessons.count }
    private var fill: Color { TilePalette.color(at: Library.courses.firstIndex { $0.id == course.id } ?? 0) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Mascot(pose: course.pose, size: Theme.Size.tileArt)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.tileArt)
                // Starts below the heart and crown discs, so the corners never sit on Biscuit.
                .padding(.top, Theme.Size.heartDisc + Theme.Spacing.xs)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(isComplete ? "Completed" : course.lessons.count == 1 ? "1 lesson" : "\(course.lessons.count) lessons")
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(.white)
                Text(course.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2, reservesSpace: true)
                    .multilineTextAlignment(.leading)
                ProgressBar(value: Double(done) / Double(max(course.lessons.count, 1)), fill: .white,
                            track: .white.opacity(0.25))
                    .padding(.top, Theme.Spacing.xxs)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.sm)
        }
        .frame(width: width)
        .frame(maxWidth: width == nil ? .infinity : nil)
        .background(fill, in: .rect(cornerRadius: Theme.Radius.row))
        .overlay(alignment: .topTrailing) {
            FavoriteButton(id: course.id, onTile: true)
                .padding(Theme.Spacing.xxs)
        }
        .overlay(alignment: .topLeading) {
            if isLocked {
                Image(systemName: "crown.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.onSun)
                    .frame(width: Theme.Size.heartDisc, height: Theme.Size.heartDisc)
                    .background(Theme.sun, in: .circle)
                    .padding(Theme.Spacing.xs + Theme.Spacing.xxs)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        // Fixed-width tiles: text stops growing at the largest non-accessibility size so titles fit.
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .favoriteAction(id: course.id, label: course.title, value: accessibilityValue)
    }

    private var accessibilityValue: String {
        let progress = isComplete ? "Completed" : course.lessons.count == 1 ? "Not started" : "\(done) of \(course.lessons.count) lessons done"
        return isLocked ? "\(progress), included with a subscription" : progress
    }
}
