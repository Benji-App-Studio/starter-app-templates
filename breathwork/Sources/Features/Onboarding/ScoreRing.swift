import SwiftUI

/// The Breath Score on an open gauge (a three-quarter arc) that fills once.
struct ScoreRing: View {
    let score: Int
    var size: CGFloat = 180
    var lineWidth: CGFloat = 12
    private let track: Color = .white.opacity(0.12)
    private let ink: Color = Theme.Dusk.ink

    /// How much of the circle the gauge covers.
    private static let sweep: CGFloat = 0.75

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: Self.sweep)
                .stroke(track, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(135))
            Circle()
                .trim(from: 0, to: shown ? Self.sweep * CGFloat(score) / 100 : 0)
                .stroke(Theme.breathGradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(135))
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
