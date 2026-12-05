import SwiftUI

/// "Read a total of N books": a curve that rises from today to the yearly goal and draws itself
/// once when the card appears.
struct BooksCurveCard: View {
    let books: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Read a total of \(books) book\(books == 1 ? "" : "s")")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            ZStack {
                RisingCurve()
                    .trim(from: 0, to: drawn ? 1 : 0)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.chart, lineCap: .round))
                RisingCurve(closed: true)
                    .fill(Theme.accentSoft)
                    .opacity(drawn ? 1 : 0)
                    .zIndex(-1)
            }
            .frame(height: Theme.Size.smallArt)
            .overlay(alignment: .bottomLeading) { tag("Today") }
            .overlay(alignment: .topTrailing) { tag("\(books) book\(books == 1 ? "" : "s")", filled: true) }
            .padding(.top, Theme.Spacing.xs)
            HStack {
                Text("Now")
                Spacer()
                Text("1 year")
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
        }
        .card(padding: Theme.Spacing.lg)
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("In a year you will have read \(books) books")
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { drawn = true }
        }
    }

    private func tag(_ text: String, filled: Bool = false) -> some View {
        Text(text)
            .font(Theme.Typeface.label)
            .foregroundStyle(filled ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(filled ? Theme.accent : Theme.well, in: .capsule)
    }
}
