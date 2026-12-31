import SwiftUI

/// The daily goal as a row of small cards: solid for each card studied today, open for what is left. A
/// goal over 20 shares its cards out over 20 places.
struct GoalCards: View {
    let studied: Int
    let goal: Int

    var body: some View {
        let places = min(20, max(1, goal))
        let filled = min(places, Int((Double(studied) / Double(max(1, goal)) * Double(places)).rounded(.down)))
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 3) {
                ForEach(0..<places, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2.5)
                        .fill(.white.opacity(0.24))
                        .overlay {
                            RoundedRectangle(cornerRadius: 2.5)
                                .fill(.white)
                                .mask(alignment: .bottom) { Rectangle().frame(height: index < filled ? 18 : 0) }
                                .animation(Motion.step.delay(Double(index) * 0.02), value: filled)
                        }
                        .frame(height: 18)
                        .frame(maxWidth: 22)
                }
            }
            Text("\(min(studied, goal)) of \(goal) today")
                .font(Theme.Typeface.caption.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(.white.opacity(0.85))
                .contentTransition(.numericText())
        }
        .accessibilityElement()
        .accessibilityLabel("Daily goal: \(studied) of \(goal) cards")
    }
}
