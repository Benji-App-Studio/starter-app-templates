import SwiftUI

/// "How was it?" Three faces; the pick is saved with the round.
struct RatingFaces: View {
    @Binding var rating: Int?

    private let options: [(value: Int, symbol: String, title: String)] = [
        (1, "face.dashed", "Too hard"),
        (2, "face.smiling", "Just right"),
        (3, "star.circle.fill", "Loved it"),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("How was this game?")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(options, id: \.value) { option in
                    let isOn = rating == option.value
                    Button { rating = option.value } label: {
                        VStack(spacing: Theme.Spacing.xxs) {
                            Image(systemName: option.symbol)
                                .font(.title2)
                            Text(option.title)
                                .font(Theme.Typeface.small)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.answerHeight)
                        .background(isOn ? Theme.accent : Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
                        .contentShape(.rect(cornerRadius: Theme.Radius.row))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                    .accessibilityIdentifier("rate-\(option.value)")
                }
            }
            .motion(Motion.quick, value: rating)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
    }
}
