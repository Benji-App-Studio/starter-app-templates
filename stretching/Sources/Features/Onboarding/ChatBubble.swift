import SwiftUI

/// One message. Noa's sit on the left in grey with her face beside the last one; yours sit on the
/// right in plum.
struct ChatBubble: View {
    let text: String
    var fromCoach = true
    var showsAvatar = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// The empty side of the row. Narrower at the accessibility text sizes, so long words fit.
    private var gap: CGFloat { typeSize.isAccessibilitySize ? Theme.Spacing.xs : Theme.Spacing.section }

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            if fromCoach {
                CoachAvatar()
                    .opacity(showsAvatar ? 1 : 0)
            } else {
                Spacer(minLength: gap)
            }
            Text(text)
                .font(Theme.Typeface.body)
                .foregroundStyle(fromCoach ? Theme.ink : Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(fromCoach ? Theme.bubble : Theme.accent, in: .rect(cornerRadius: Theme.Radius.bubble))
                .fixedSize(horizontal: false, vertical: true)
            if fromCoach {
                Spacer(minLength: gap)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(fromCoach ? "Noa: \(text)" : "You: \(text)")
    }
}
