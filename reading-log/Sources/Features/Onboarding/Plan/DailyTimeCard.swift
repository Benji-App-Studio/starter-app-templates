import SwiftUI

/// "Reading time/day": the daily goal on a scale from 0 to an hour or more, with what it adds up
/// to in a year.
struct DailyTimeCard: View {
    let minutes: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var filled = false

    private var share: Double { min(Double(minutes) / 60, 1) }
    private var hoursPerYear: Int { minutes * 365 / 60 }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text("Reading time/day")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(minutes)m")
                    .font(Theme.Typeface.stat)
                    .foregroundStyle(Theme.accent)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(Theme.accent)
                        .frame(width: max(Theme.Spacing.sm, proxy.size.width * (filled ? share : 0)))
                }
            }
            .frame(height: Theme.Spacing.sm)
            HStack {
                Text("0m")
                Spacer()
                Text("Daily reading session")
                Spacer()
                Text("60m+")
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
            Text("\(minutes) minutes a day is about \(hoursPerYear) hours of reading in a year.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(minutes) minutes of reading a day, about \(hoursPerYear) hours a year")
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { filled = true }
        }
    }
}
