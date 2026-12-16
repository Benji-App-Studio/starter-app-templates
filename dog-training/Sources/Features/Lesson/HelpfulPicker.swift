import SwiftUI

/// "Was it helpful?" under a hairline at the end of a lesson's last page: three round buttons
/// (thumbs down, not sure, thumbs up). The picked one gets an accent ring; tapping it again clears it.
struct HelpfulPicker: View {
    @Binding var rating: Int?

    private let options: [(value: Int, symbol: String, picked: String, label: String)] = [
        (-1, "hand.thumbsdown", "hand.thumbsdown.fill", "Not really"),
        (0, "questionmark", "questionmark", "Not sure"),
        (1, "hand.thumbsup", "hand.thumbsup.fill", "Yes"),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.hairline)
                .padding(.bottom, Theme.Spacing.xs)
            Text("Was it helpful?")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: Theme.Spacing.section) {
                ForEach(options, id: \.value) { option in
                    let isPicked = rating == option.value
                    Button {
                        rating = isPicked ? nil : option.value
                    } label: {
                        Image(systemName: isPicked ? option.picked : option.symbol)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(isPicked ? Theme.accent : Theme.ink)
                            .contentTransition(.symbolEffect(.replace))
                            .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                            .background(Theme.surface, in: .circle)
                            .overlay {
                                Circle().strokeBorder(isPicked ? Theme.accent : Theme.hairline,
                                                      lineWidth: isPicked ? Theme.Stroke.selected + 1 : Theme.Stroke.hairline)
                            }
                            .contentShape(.circle)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(option.label)
                    .accessibilityAddTraits(isPicked ? .isSelected : [])
                }
            }
            .motion(Motion.quick, value: rating)
        }
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: rating)
    }
}
