import SwiftUI

/// A popular programme as a row: thumbnail, name, lessons and minutes, chevron.
struct ProgramRow: View {
    let course: Course
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                ArtImage(name: course.art)
                    .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                    .background(course.tint.color, in: .rect(cornerRadius: Theme.Radius.small))
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(course.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Text("\(course.lessons.count) lessons  |  \(course.minutes) min")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isLocked { ProBadge() }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
    }
}
