import SwiftUI

/// The next seven days as stacks of cards, so a busy day can be seen coming.
struct ForecastPanel: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let forecast: Forecast
    @State private var isDealt = false

    private static let layers = 12

    var body: some View {
        let peak = max(1, forecast.due.max() ?? 1)
        let total = forecast.due.reduce(0, +)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Coming back this week")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(summary(total))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                ForEach(forecast.due.indices, id: \.self) { offset in
                    column(offset, count: forecast.due[offset], peak: peak)
                }
            }
            // Seven columns: past this size the numbers would not fit side by side.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.flashcard))
        .task {
            try? await Task.sleep(for: Motion.beforeMoment)
            isDealt = true
        }
    }

    private func summary(_ total: Int) -> String {
        let new = forecast.new == 1 ? "1 new card waits" : "\(forecast.new) new cards wait"
        let reviews = total == 0 ? "No reviews planned" : total == 1 ? "1 review" : "\(total) reviews"
        return forecast.new == 0 ? "\(reviews)." : "\(reviews). \(new) beside them."
    }

    private func column(_ offset: Int, count: Int, peak: Int) -> some View {
        let day = Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now
        let height = count == 0 ? 0 : max(1, Int((Double(count) / Double(peak) * Double(Self.layers)).rounded()))
        return VStack(spacing: Theme.Spacing.xs) {
            Text(count == 0 ? " " : "\(count)")
                .font(Theme.Typeface.caption.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
            ZStack(alignment: .bottom) {
                Capsule().fill(Theme.raised).frame(height: 3)
                VStack(spacing: 1.5) {
                    ForEach(0..<height, id: \.self) { layer in
                        let order = height - 1 - layer
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(offset == 0 ? Theme.flame : Theme.accent)
                            .frame(height: 5)
                            .rotationEffect(.degrees([0, -1.4, 1, 0.5, -0.8][order % 5]))
                            .offset(y: isDealt ? 0 : -90)
                            .opacity(isDealt ? 1 : 0)
                            .animation(Motion.reduced(Motion.stack(day: offset, layer: order), reduceMotion: reduceMotion), value: isDealt)
                    }
                }
                .padding(.bottom, 4)
            }
            .frame(height: 84, alignment: .bottom)
            Text(offset == 0 ? "Today" : day.formatted(.dateTime.weekday(.abbreviated)))
                .font(Theme.Typeface.caption.weight(offset == 0 ? .bold : .regular))
                .foregroundStyle(offset == 0 ? Theme.ink : Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement()
        .accessibilityLabel("\(offset == 0 ? "Today" : day.formatted(.dateTime.weekday(.wide))): \(count) reviews")
    }
}
