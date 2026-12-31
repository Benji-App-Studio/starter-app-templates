import SwiftUI

/// One statement, with what a yes changes printed under it.
struct HabitCard: View {
    let question: HabitQuestion
    /// True for the yes stamp, false for no, nil for none.
    let stamp: Bool?
    let strength: Double

    var body: some View {
        let cover = DeckCover.cover(id: question.cover) ?? .standard
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: question.symbol)
                .font(.system(size: 34, weight: .bold))
                .frame(height: 44)
                .accessibilityHidden(true)
            Text(question.text)
                .font(Theme.Typeface.title)
                .minimumScaleFactor(0.6)
            Text(question.effect)
                .font(Theme.Typeface.callout)
                .opacity(0.85)
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(cover.ink)
        // A picture of a card: it keeps its size, so its words stop growing.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(Theme.Spacing.xl)
        .frame(width: 236, height: 290)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.flashcard)
                .fill(cover.color)
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.flashcard).strokeBorder(.white.opacity(0.3), lineWidth: 1.5) }
                .shadow(color: .black.opacity(0.14), radius: 8, y: 4)
        }
        .overlay(alignment: stamp == false ? .topTrailing : .topLeading) {
            if let stamp {
                InkStamp(text: stamp ? "Yes" : "No", color: cover.ink, angle: stamp ? -11 : 11, strength: strength)
                    .padding(Theme.Spacing.md)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
