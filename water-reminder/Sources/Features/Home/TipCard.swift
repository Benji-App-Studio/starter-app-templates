import SwiftUI

/// A tip's illustration with its title on top: big on Home, small in the library.
struct TipCard: View {
    let tip: Tip
    let isRead: Bool
    var locked = false
    var large = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Color.clear
                .overlay {
                    Image(decorative: tip.art)
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
            LinearGradient(colors: [.clear, Color(light: tip.tint, dark: tip.tint).opacity(0.95)], startPoint: .center, endPoint: .bottom)
            Text(tip.title)
                .font(large ? Theme.Typeface.title : Theme.Typeface.subheadline.weight(.bold))
                .foregroundStyle(Color(light: 0x13253F, dark: 0x13253F))
                .multilineTextAlignment(.leading)
                .lineLimit(large ? 4 : 3)
                .minimumScaleFactor(Theme.Scale.line)
                .padding(large ? Theme.Spacing.xl : Theme.Spacing.sm)
        }
        .overlay(alignment: .topTrailing) {
            if isRead || locked {
                Image(systemName: locked ? "lock.fill" : "checkmark")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 24)
                    .background(locked ? Theme.secondary : Theme.mint, in: .circle)
                    .padding(Theme.Spacing.sm)
            }
        }
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tip.title)
        .accessibilityValue(isRead ? "Read" : locked ? "Pro" : "")
    }
}
