import SwiftUI

/// The learned cards at the top of the study screen: a small pile that grows, and how many are done.
struct LearnedPile: View {
    let learned: Int
    let total: Int
    let ink: Color

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(ink.opacity(0.45), style: StrokeStyle(lineWidth: 1.5, dash: [3, 2.5]))
                    .frame(width: 21, height: 28)
                ForEach(0..<min(3, learned), id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.paper)
                        .overlay { RoundedRectangle(cornerRadius: 4).strokeBorder(Theme.paperEdge) }
                        .frame(width: 21, height: 28)
                        .rotationEffect(.degrees([-7, 5, -1][index]))
                        .transition(.identity)
                }
            }
            .frame(width: 28, height: 32)
            Text("\(learned) of \(total)")
                .font(Theme.Typeface.callout.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(ink)
                .contentTransition(.numericText(value: Double(learned)))
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement()
        .accessibilityLabel("\(learned) of \(total) cards done")
    }
}
