import SwiftUI

/// A chat bubble: Dozy's with a small avatar, the person's in the moon's colour on the right.
struct ChatBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            if message.isFromPerson {
                Spacer(minLength: Theme.Spacing.hero)
            } else {
                Image(decorative: "dozy-welcome")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)
                    .accessibilityHidden(true)
            }
            Text(message.text)
                .font(Theme.Typeface.body)
                .foregroundStyle(message.isFromPerson ? Theme.skyTop : Theme.onSky)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(message.isFromPerson ? Theme.moon : Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.card))
                .fixedSize(horizontal: false, vertical: true)
            if !message.isFromPerson {
                Spacer(minLength: Theme.Spacing.hero)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message.isFromPerson ? "You: \(message.text)" : "Dozy: \(message.text)")
    }
}
