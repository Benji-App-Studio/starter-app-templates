import SwiftUI

/// A thin capsule bar for one macro: grams eaten of the goal.
struct MacroBar: View {
    let label: String
    let eaten: Double
    let goal: Double
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.body)
            Capsule()
                .fill(Theme.track)
                .frame(height: 6)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(color)
                            .frame(width: proxy.size.width * min(goal > 0 ? eaten / goal : 0, 1))
                    }
                }
                .animation(Motion.ring(reduceMotion: reduceMotion), value: eaten)
            Text("\(Int(eaten)) / \(Int(goal)) g")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label) \(Int(eaten)) of \(Int(goal)) grams")
    }
}
