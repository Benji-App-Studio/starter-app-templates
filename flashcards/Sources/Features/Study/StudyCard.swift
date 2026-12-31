import SwiftUI

/// A card on the study table: the question on one side, the answer under a ruled line on the other.
struct StudyCard: View {
    let content: CardContent
    let appearance: CardAppearance
    let isTurned: Bool
    var stamp: Grade?
    var stampStrength = 0.0
    var onSpeak: (() -> Void)?

    var body: some View {
        FlipCard(flipped: isTurned) {
            CardFace(side: content.front, appearance: appearance, onSpeak: onSpeak)
        } back: {
            CardFace(side: content.back, question: content.front.text.isEmpty ? nil : content.front.text,
                     appearance: appearance, onSpeak: onSpeak)
        }
        .overlay(alignment: stamp == .notQuite ? .topTrailing : .topLeading) {
            if let stamp {
                InkStamp(grade: stamp, strength: stampStrength)
                    .padding(Theme.Spacing.lg)
                    .padding(.top, Theme.Spacing.xxs)
            }
        }
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.flashcard)
                .fill(.black.opacity(0.001))
                .shadow(color: .black.opacity(0.14), radius: 8, y: 4)
        }
    }
}
