import SwiftUI

/// A ring that fills once to a percentage, with the number inside and a label under it.
struct NutritionRing: View {
    let title: String
    let percent: Int
    let color: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                Circle().stroke(Theme.track, lineWidth: Theme.Stroke.ring)
                Circle()
                    .trim(from: 0, to: shown ? Double(percent) / 100 : 0)
                    .stroke(color, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(percent)%")
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(Theme.ink)
            }
            .frame(width: Theme.Size.nutritionRing, height: Theme.Size.nutritionRing)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) \(percent) percent")
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { shown = true }
        }
    }
}
