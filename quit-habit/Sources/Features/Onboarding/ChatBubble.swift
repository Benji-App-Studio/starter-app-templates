import SwiftUI

/// A speech bubble on a chat page: the speaker's coloured name tag over its top corner, the line
/// inside, and a tail pointing down at whoever stands on the hill below. With no speaker the bubble is
/// a centred announcement ("Congratulations!").
struct ChatBubble: View {
    let line: ChatLine
    /// Which side the name tag and tail sit on; the duo page alternates them.
    var isTrailing = false

    private var isAnnouncement: Bool { line.speaker == nil }

    var body: some View {
        VStack(alignment: isAnnouncement ? .center : .leading, spacing: Theme.Spacing.sm) {
            if let title = line.title {
                Text(title)
                    .font(isAnnouncement ? Theme.Typeface.title : Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    // An announcement is one or two words: it shrinks to stay whole instead of
                    // breaking mid-word at the largest text sizes.
                    .lineLimit(isAnnouncement ? 1 : nil)
                    .minimumScaleFactor(isAnnouncement ? Theme.Scale.hero : 1)
            }
            Text(LocalizedStringKey(line.text))
                .font(Theme.Typeface.chat)
                .foregroundStyle(isAnnouncement ? Theme.secondary : Theme.ink)
                .multilineTextAlignment(isAnnouncement ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, isAnnouncement ? Theme.Spacing.lg : Theme.Spacing.lg + Theme.Spacing.xxs)
        .padding(.bottom, Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: isAnnouncement ? .center : .leading)
        .background {
            BubbleShape(tailOnBottom: true, position: isTrailing ? 0.7 : (isAnnouncement ? 0.5 : 0.35))
                .fill(Theme.surface.opacity(0.96))
                .shadow(color: Theme.shadowAmbient, radius: 12, y: 4)
        }
        .overlay(alignment: isTrailing ? .topTrailing : .topLeading) {
            if let speaker = line.speaker {
                Text(speaker.name)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(speaker.onTag)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs + 2)
                    .background(speaker.tag, in: .rect(cornerRadius: Theme.Radius.tag))
                    // The tag hangs over the bubble's top edge at a fixed offset; capped so at the
                    // largest text sizes it never grows down over the first line.
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .offset(x: isTrailing ? -Theme.Spacing.md : Theme.Spacing.md, y: -Theme.Spacing.sm - Theme.Spacing.xxs)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        let words = [line.speaker?.name, line.title, line.text.replacingOccurrences(of: "**", with: "")]
        return words.compactMap(\.self).joined(separator: ". ")
    }
}
