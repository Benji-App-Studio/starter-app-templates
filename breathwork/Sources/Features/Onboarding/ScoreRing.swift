import SwiftUI

/// The Breath Score in a ring that fills once.
struct ScoreRing: View {
    let score: Int
    var size: CGFloat = 180
    var lineWidth: CGFloat = 12
    var track: Color = .white.opacity(0.12)
    var ink: Color = Theme.Dusk.ink

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        ZStack {
            Circle().stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: shown ? CGFloat(score) / 100 : 0)
                .stroke(Theme.breathGradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(shown ? score : 0)")
                    .font(.system(size: size * 0.32, weight: .bold, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText(value: Double(shown ? score : 0)))
                Text("out of 100")
                    .font(Theme.Typeface.caption)
                    .opacity(0.75)
            }
            .foregroundStyle(ink)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Breath Score \(score) out of 100")
        .onAppear {
            withAnimation(Motion.gated(Motion.draw, reduceMotion: reduceMotion)) { shown = true }
        }
    }
}
