import SwiftUI

/// The sleep quality dial: a half ring that fills to the score, the number under its arch.
struct QualityGauge: View {
    /// 0 to 100, or nil before any night is rated.
    let score: Int?

    private let line: CGFloat = 14

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0.5, to: 1)
                .stroke(Theme.veil, style: StrokeStyle(lineWidth: line, lineCap: .round))
            Circle()
                .trim(from: 0.5, to: 0.5 + 0.5 * Double(score ?? 0) / 100)
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: line, lineCap: .round))
                .animation(Motion.level, value: score)
        }
        .padding(line / 2)
        .frame(width: Theme.Size.quality, height: Theme.Size.quality)
        // Only the top half is drawn, so the frame keeps only that half.
        .frame(height: Theme.Size.quality / 2 + line, alignment: .top)
        .overlay(alignment: .bottom) {
            VStack(spacing: 0) {
                Text(score.map(String.init) ?? "–")
                    .font(Theme.Typeface.greeting.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text("Sleep quality")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        // The number sits inside a fixed arch, so it stops growing at xxxLarge; VoiceOver reads it.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sleep quality")
        .accessibilityValue(score.map { "\($0) out of 100" } ?? "No nights rated yet")
    }
}
