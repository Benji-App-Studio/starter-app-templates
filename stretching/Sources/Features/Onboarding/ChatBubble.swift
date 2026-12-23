import SwiftUI

/// One of Noa's messages: her face beside a soft bubble, with an optional bold headline. Under
/// "Help me choose" the same bubble asks the questions.
struct ChatBubble: View {
    let text: String
    var title: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// The empty side of the row. Narrower at the accessibility text sizes, so long words fit.
    private var gap: CGFloat { typeSize.isAccessibilitySize ? Theme.Spacing.xs : Theme.Spacing.section }

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            CoachAvatar(size: typeSize.isAccessibilitySize ? Theme.Size.avatar : Theme.Size.chatAvatar)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                if let title {
                    Text(title)
                        .font(Theme.Typeface.headline)
                }
                Text(text)
                    .font(Theme.Typeface.body)
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.bubble, in: .rect(cornerRadius: Theme.Radius.bubble))
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: gap)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Noa: \([title, text].compactMap(\.self).joined(separator: ". "))")
    }
}
