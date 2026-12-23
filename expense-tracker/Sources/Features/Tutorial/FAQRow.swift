import SwiftUI

/// A question that opens to show its answer, ruled with a hairline.
struct FAQRow: View {
    let item: TutorialContent.Question
    let isOpen: Bool
    let toggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: toggle) {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(item.question)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Theme.accent.opacity(0.7))
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .padding(.vertical, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.row)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
            if isOpen {
                Text(item.answer)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Theme.Spacing.sm)
                    .transition(.opacity)
            }
            HairlineRule()
        }
    }
}
