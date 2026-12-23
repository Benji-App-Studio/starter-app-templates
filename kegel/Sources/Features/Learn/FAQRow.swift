import SwiftUI

/// One question that opens to show its answer.
struct FAQRow: View {
    let item: FAQItem
    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Button {
                withAnimation(Motion.animation(Motion.quick, reduceMotion: reduceMotion)) { isOpen.toggle() }
            } label: {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Text(item.question)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.down")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
            if isOpen {
                Text(item.answer)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
        }
        .card(padding: Theme.Spacing.md)
        .sensoryFeedback(.selection, trigger: isOpen)
    }
}
