import SwiftUI

/// A small ring with a value in the middle, for the goal reveal's macros.
struct MacroRing: View {
    let label: String
    let grams: Int
    let color: Color
    var progress: Double = 1
    /// Grows with the text size, up to a size where two rings still fit side by side.
    @ScaledMetric(relativeTo: .caption) private var ring: CGFloat = 60

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                Circle().stroke(Theme.track, lineWidth: 6)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(grams) g")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.ink)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                    .padding(Theme.Spacing.xxs)
            }
            .frame(width: min(ring, 120), height: min(ring, 120))
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.body)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label) \(grams) grams")
    }
}
