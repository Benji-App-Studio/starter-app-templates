import SwiftUI

/// The six main emotions in a ring, plus "I'm feeling indifferent today". Choosing one clears the
/// other; tapping the chosen face again clears it.
struct EmotionRing: View {
    @Binding var selection: CheckInEmotion?
    @Binding var indifferent: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 3)

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            if typeSize.isAccessibilitySize {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.xs) { faces }
            } else {
                GeometryReader { proxy in
                    let radius = min(proxy.size.width, proxy.size.height) / 2 - Theme.Size.faceLarge * 0.7
                    ZStack {
                        ForEach(Array(CheckInEmotion.allCases.enumerated()), id: \.element) { index, emotion in
                            let angle = Double(index) / Double(CheckInEmotion.allCases.count) * 2 * .pi - .pi / 2
                            face(emotion)
                                .frame(width: Theme.Size.faceLarge * 1.4)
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

    @ViewBuilder private var faces: some View {
        ForEach(CheckInEmotion.allCases) { face($0) }
    }

    private func face(_ emotion: CheckInEmotion) -> some View {
        FaceTile(title: emotion.title, art: emotion.art, isSelected: selection == emotion, size: Theme.Size.faceLarge) {
            selection = selection == emotion ? nil : emotion
            if selection != nil { indifferent = false }
        }
    }
}
