import SwiftUI

/// A wide course card: name and Start on the left, the picture on the right.
struct FeatureCard: View {
    let course: Course
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .bottom, spacing: 0) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    if isLocked { ProBadge() } else { Pill(text: "\(course.lessons.count) lessons") }
                    Text(course.title)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                        .minimumScaleFactor(0.85)
                    Spacer(minLength: Theme.Spacing.xs)
                    Label("Start", systemImage: "play.fill")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(height: 36)
                        .background(Theme.surface, in: .capsule)
                }
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                ArtImage(name: course.art)
                    .frame(width: 120, height: 150)
            }
            .frame(width: 300, height: Theme.Size.courseCard + Theme.Spacing.section)
            .background(course.tint.color, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
    }
}
