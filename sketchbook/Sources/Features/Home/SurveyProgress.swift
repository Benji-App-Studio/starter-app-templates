import SwiftUI

/// One short bar per question under the survey header; answered and current ones fill in.
struct SurveyProgress: View {
    let step: Int
    let count: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index <= step ? Theme.ink : Theme.hairline)
                    .frame(height: 4)
            }
        }
        .animation(reduceMotion ? nil : Motion.step, value: step)
        .accessibilityElement()
        .accessibilityLabel("Question \(min(step + 1, count)) of \(count)")
    }
}
