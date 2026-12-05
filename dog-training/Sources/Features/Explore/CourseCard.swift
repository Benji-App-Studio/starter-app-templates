import SwiftUI

/// A course on the rails and in the grids: Biscuit on the course colour, the title, lesson count and
/// progress, a heart, and a crown when it needs a subscription.
struct CourseCard: View {
    let course: Course
    let done: Int
    var isLocked = false
    var width: CGFloat? = Theme.Size.tile

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Mascot(pose: course.pose, size: Theme.Size.smallArt)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.smallArt + Theme.Spacing.md)
                .background(course.kind.fill, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay(alignment: .topTrailing) {
                    FavoriteButton(id: course.id)
                }
                .overlay(alignment: .topLeading) {
                    if isLocked {
                        Image(systemName: "crown.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Theme.onCaramel)
                            .padding(Theme.Spacing.xs)
                            .background(Theme.caramel, in: .circle)
                            .padding(Theme.Spacing.xs)
                            .accessibilityLabel("Included with a subscription")
                    }
                }
            Text(course.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
            Text(done == course.lessons.count ? "Completed" : course.lessons.count == 1 ? "1 lesson" : "\(course.lessons.count) lessons")
                .font(Theme.Typeface.caption)
                .foregroundStyle(done == course.lessons.count ? Theme.mint : Theme.muted)
            ProgressBar(value: Double(done) / Double(max(course.lessons.count, 1)), fill: Theme.mint)
        }
        .padding(Theme.Spacing.sm)
        .frame(width: width)
        .frame(maxWidth: width == nil ? .infinity : nil)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .favoriteAction(id: course.id, label: course.title, value: accessibilityValue)
    }

    private var accessibilityValue: String {
        let progress = done == course.lessons.count ? "Completed" : course.lessons.count == 1 ? "Not started" : "\(done) of \(course.lessons.count) lessons done"
        return isLocked ? "\(progress), included with a subscription" : progress
    }
}
