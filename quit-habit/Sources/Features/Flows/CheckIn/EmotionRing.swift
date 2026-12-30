import SwiftUI

/// The six main emotions in a ring, plus "I'm feeling indifferent today". Choosing one clears the
/// other; tapping the chosen face again clears it.
struct EmotionRing: View {
    @Binding var selection: CheckInEmotion?
    @Binding var indifferent: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            if typeSize.isAccessibilitySize {
                EvenGrid(spacing: Theme.Spacing.xs) {
                    ForEach(CheckInEmotion.allCases) { face($0, size: Theme.Size.faceLarge, fillsHeight: true) }
                }
            } else {
                GeometryReader { proxy in
                    // The faces shrink with the ring, so the tiles never touch on a small phone.
                    let size = min(Theme.Size.faceLarge, proxy.size.width * 0.185)
                    let radius = proxy.size.width / 2 - size * 0.7
                    ZStack {
                        ForEach(Array(CheckInEmotion.allCases.enumerated()), id: \.element) { index, emotion in
                            let angle = Double(index) / Double(CheckInEmotion.allCases.count) * 2 * .pi - .pi / 2
                            face(emotion, size: size)
                                .frame(width: size * 1.4)
                                .offset(x: cos(angle) * radius, y: sin(angle) * radius)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .aspectRatio(1, contentMode: .fit)
            }
            ChoiceChip(title: "I'm feeling indifferent today", isSelected: indifferent) {
                indifferent.toggle()
                if indifferent { selection = nil }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .sensoryFeedback(.selection, trigger: indifferent)
    }

    private func face(_ emotion: CheckInEmotion, size: CGFloat, fillsHeight: Bool = false) -> some View {
        FaceTile(title: emotion.title, art: emotion.art, isSelected: selection == emotion, fillsHeight: fillsHeight, size: size) {
            selection = selection == emotion ? nil : emotion
            if selection != nil { indifferent = false }
        }
    }
}
