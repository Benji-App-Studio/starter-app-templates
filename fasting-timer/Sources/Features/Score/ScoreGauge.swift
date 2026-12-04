import SwiftUI

/// A three-quarter gauge with today's score in the middle: "72 of 100".
struct ScoreGauge: View {
    let score: Int

    private let sweep = 0.75
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: sweep)
                .stroke(Theme.track, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                .rotationEffect(.degrees(135))
            Circle()
                .trim(from: 0, to: shown ? sweep * Double(score) / 100 : 0)
                .stroke(AngularGradient(colors: [Theme.apricot, Theme.accent], center: .center, startAngle: .degrees(0), endAngle: .degrees(270)),
                        style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                .rotationEffect(.degrees(135))
            VStack(spacing: 0) {
                Text("\(score)")
                    .font(Theme.Typeface.bigNumber.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(score)))
                Text("of 100").font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
            }
        }
        .frame(width: Theme.Size.gauge, height: Theme.Size.gauge)
        .animation(Motion.value, value: score)
        .onAppear {
            // The focal motion on Score: the arc fills to today's value. Reduce Motion shows it filled.
            withAnimation(Motion.animation(Motion.value, reduceMotion: reduceMotion)) { shown = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Today's score")
        .accessibilityValue("\(score) of 100")
    }
}
