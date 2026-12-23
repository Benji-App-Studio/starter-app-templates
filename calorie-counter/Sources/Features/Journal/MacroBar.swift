import SwiftUI

/// A short bar for one macro on the Journal header, with its name underneath. The grams live in the
/// rings that open below.
struct MacroBar: View {
    let label: String
    let eaten: Double
    let goal: Double
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Capsule()
                .fill(Theme.surface.opacity(0.6))
                .frame(height: 5)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(color)
                            .frame(width: proxy.size.width * min(goal > 0 ? eaten / goal : 0, 1))
                    }
                }
                .animation(Motion.ring(reduceMotion: reduceMotion), value: eaten)
            Text(label)
                .font(Theme.Typeface.footnote.weight(.semibold))
                .foregroundStyle(Theme.body)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label) \(Int(eaten.rounded())) of \(Int(goal.rounded())) grams")
    }
}
