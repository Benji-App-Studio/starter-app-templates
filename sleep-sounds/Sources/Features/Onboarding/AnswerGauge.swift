import SwiftUI

/// A small gold ring filled part of the way: how many hours an answer stands for.
struct AnswerGauge: View {
    let fraction: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.onSky.opacity(0.18), lineWidth: 3)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Theme.moon, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}
