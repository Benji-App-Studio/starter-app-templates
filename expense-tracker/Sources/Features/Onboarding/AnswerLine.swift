import SwiftUI

/// An answered question, collapsed into one ruled line: "Monthly budget ........ $2,750".
struct AnswerLine: View {
    let label: String
    let value: String
    /// Amounts are set in the serif like every other amount; words stay in the text face.
    var isAmount = false

    var body: some View {
        VStack(spacing: 0) {
            LeaderRow(label: label) {
                Text(value)
                    .font(isAmount ? Theme.Typeface.money : Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
            }
            .padding(.vertical, Theme.Spacing.sm)
            Rule()
        }
    }
}
