import SwiftUI

/// Up to three small cards held like a hand of cards. With none left, the empty places are drawn.
struct CardFan: View {
    let cards: [CardContent]

    var body: some View {
        ZStack {
            ForEach((0..<3).reversed(), id: \.self) { index in
                let angle = [-10.0, 3, 15][index]
                Group {
                    if index < cards.count {
                        face(cards[index])
                    } else {
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(.white.opacity(0.35), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    }
                }
                .frame(width: 76, height: 104)
                .rotationEffect(.degrees(angle), anchor: .bottom)
                .offset(x: [-20, -6, 8][index], y: 6)
                .zIndex(Double(-index))
            }
        }
    }

    private func face(_ card: CardContent) -> some View {
        VStack {
            if let photo = card.front.photo, card.front.text.isEmpty {
                CardPhoto(data: photo)
            } else {
                Text(card.front.text)
                    // A flag alone is the picture of its card. One long word gets smaller, never cut in two.
                    .font(.system(size: card.front.isSpoken ? 14 : 38, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .lineLimit(card.front.text.contains(" ") ? nil : 1)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(Theme.onPaper)
            }
        }
        .padding(7)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.paper, in: .rect(cornerRadius: 10))
        .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.paperEdge) }
        .shadow(color: .black.opacity(0.16), radius: 4, y: 2)
    }
}
