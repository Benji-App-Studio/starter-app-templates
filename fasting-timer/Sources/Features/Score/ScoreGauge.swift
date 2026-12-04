import SwiftUI

/// A three-quarter gauge with today's score in the middle: "72 of 100".
struct ScoreGauge: View {
    let score: Int

    private let sweep = 0.75

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: sweep)
                .stroke(Theme.track, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                .rotationEffect(.degrees(135))
            Circle()
                .trim(from: 0, to: sweep * Double(score) / 100)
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
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Today's score")
        .accessibilityValue("\(score) of 100")
    }
}
