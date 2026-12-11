import SwiftUI

/// One message. Noa's sit on the left in grey with her face beside the last one; yours sit on the
/// right in plum.
struct ChatBubble: View {
    let text: String
    var fromCoach = true
    var showsAvatar = false

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            if fromCoach {
                CoachAvatar()
                    .opacity(showsAvatar ? 1 : 0)
            } else {
                Spacer(minLength: Theme.Spacing.section)
            }
            Text(text)
                .font(Theme.Typeface.body)
                .foregroundStyle(fromCoach ? Theme.ink : Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(fromCoach ? Theme.bubble : Theme.accent, in: .rect(cornerRadius: Theme.Radius.bubble))
                .fixedSize(horizontal: false, vertical: true)
            if fromCoach {
                Spacer(minLength: Theme.Spacing.section)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(fromCoach ? "Noa: \(text)" : "You: \(text)")
    }
}
