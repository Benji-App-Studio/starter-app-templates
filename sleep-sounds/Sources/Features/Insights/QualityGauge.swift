import SwiftUI

/// The sleep quality dial: a half ring that fills to the score, the number in the middle.
struct QualityGauge: View {
    /// 0 to 100, or nil before any night is rated.
    let score: Int?

    var body: some View {
        ZStack(alignment: .bottom) {
            Circle()
                .trim(from: 0.5, to: 1)
                .stroke(Theme.veil, style: StrokeStyle(lineWidth: 14, lineCap: .round))
            Circle()
                .trim(from: 0.5, to: 0.5 + 0.5 * Double(score ?? 0) / 100)
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .animation(Motion.level, value: score)
            VStack(spacing: 0) {
                Text("\(score ?? 0)")
                    .font(Theme.Typeface.greeting.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text("Sleep quality")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(.bottom, Theme.Size.quality * 0.5 - 56)
        }
        .frame(width: Theme.Size.quality, height: Theme.Size.quality)
        .frame(height: Theme.Size.quality * 0.62, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sleep quality")
        .accessibilityValue(score.map { "\($0) out of 100" } ?? "No nights rated yet")
    }
}
