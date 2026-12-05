import SwiftUI

/// The mascot asking a question: a small Quill on the left and the question in a speech bubble.
struct QuestionBubble: View {
    let text: String
    var pose: MascotPose = .avatar

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            Mascot(pose: pose, size: Theme.Size.avatar)
            Text(text)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.well, in: UnevenRoundedRectangle(
                    topLeadingRadius: Theme.Radius.row, bottomLeadingRadius: Theme.Radius.small,
                    bottomTrailingRadius: Theme.Radius.row, topTrailingRadius: Theme.Radius.row
                ))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
