import SwiftUI

/// Premium in Settings: three boxes held like a hand of cards, and what is locked or open.
struct PremiumCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isActive ? "Premium is on" : "\(AppConfig.name) Premium")
                        .font(Theme.Typeface.title)
                    Text(isActive ? "Every deck, card style and speed is yours." : "Every deck, card style and speed.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if !typeSize.isAccessibilitySize { boxes }
            }
            .foregroundStyle(.white)
            .padding(Theme.Spacing.lg)
            .frame(minHeight: 112)
            .background(Theme.today, in: .rect(cornerRadius: Theme.Radius.flashcard))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(isActive)
        .accessibilityElement(children: .combine)
    }

    private var boxes: some View {
        ZStack {
            ForEach(Array(PaywallConfig.coverIDs.prefix(3).enumerated()), id: \.element) { index, id in
                DeckBox(cover: DeckCover.cover(id: id) ?? .standard, title: "", width: 50)
                    .rotationEffect(.degrees(Double(index - 1) * 13), anchor: .bottom)
                    .offset(x: CGFloat(index - 1) * 22, y: index == 1 ? -3 : 3)
                    .zIndex(index == 1 ? 1 : 0)
            }
        }
        .frame(width: 108, height: 74)
        .accessibilityHidden(true)
    }
}
