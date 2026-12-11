import SwiftUI

/// Four answers in a two-by-two grid for Number Rush and Next in Line. Positions never move, so
/// the answer you tap is where you looked.
struct AnswerGrid: View {
    let options: [Int]
    var isEnabled = true
    let onPick: (Int) -> Void

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, value in
                Button { onPick(value) } label: {
                    Text(value, format: .number)
                        .font(Theme.Typeface.answer)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.answerHeight)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.row)
                                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                        }
                        .contentShape(.rect(cornerRadius: Theme.Radius.row))
                }
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("answer-\(index)")
            }
        }
        .disabled(!isEnabled)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
