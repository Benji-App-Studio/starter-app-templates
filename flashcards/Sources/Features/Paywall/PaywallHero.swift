import SwiftUI

/// The boxes of the library fanned out like a hand of cards. A deck that was asked for lies in front.
struct PaywallHero: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let asked: StarterDeck?
    @State private var isDealt = false

    private var boxes: [StarterDeck] {
        let known = PaywallConfig.coverIDs.compactMap { id in StarterDecks.all.first { $0.id == id } }
        guard let asked else { return known }
        let others = known.filter { $0.id != asked.id }.prefix(4)
        return others.prefix(2) + [asked] + others.suffix(2)
    }

    var body: some View {
        let middle = boxes.count / 2
        ZStack {
            ForEach(Array(boxes.enumerated()), id: \.element.id) { index, deck in
                let place = index - middle
                DeckBox(cover: deck.cover, title: deck.title, width: 104, standing: place == 0 ? 3 : 0)
                    .rotationEffect(.degrees(isDealt ? Double(place) * 8 : 0), anchor: .bottom)
                    .offset(x: isDealt ? CGFloat(place) * 50 : 0, y: isDealt ? CGFloat(abs(place)) * 9 : 260)
                    .zIndex(Double(-abs(place)))
                    .animation(Motion.reduced(Motion.deal(abs(place)), reduceMotion: reduceMotion), value: isDealt)
            }
        }
        .frame(height: 168)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
        .task {
            try? await Task.sleep(for: Motion.beforeMoment)
            isDealt = true
        }
    }
}
