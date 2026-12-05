import SwiftUI

/// "Was it helpful?" with three faces. Any answer, or Skip, completes the lesson.
struct RatingPage: View {
    let onAnswer: (Int?) -> Void

    @State private var picked: Int?

    private let options: [(value: Int, symbol: String, label: String)] = [
        (-1, "hand.thumbsdown", "Not really"),
        (0, "questionmark.circle", "Not sure"),
        (1, "hand.thumbsup", "Yes"),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Mascot(pose: .reading, size: Theme.Size.stepArt)
            Text("Was it helpful?")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(options, id: \.value) { option in
                    Button {
                        picked = option.value
                        onAnswer(option.value)
                    } label: {
                        VStack(spacing: Theme.Spacing.xs) {
                            Image(systemName: option.symbol)
                                .font(.title)
                                .foregroundStyle(picked == option.value ? Theme.onAccent : Theme.accent)
                            Text(option.label)
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(picked == option.value ? Theme.onAccent : Theme.ink)
                        }
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.smallArt)
                        .background(picked == option.value ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                        .contentShape(.rect(cornerRadius: Theme.Radius.row))
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            Spacer()
            LinkButton(title: "Skip") { onAnswer(nil) }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .sensoryFeedback(.selection, trigger: picked)
    }
}
