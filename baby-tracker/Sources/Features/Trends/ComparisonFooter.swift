import SwiftUI

/// Under the chart: "↑ 3 sessions" and "More sessions than the previous 14 days."
struct ComparisonFooter: View {
    let metric: TrendMetric
    let range: TrendRange
    let current: Double?
    let previous: Double?
    @Environment(AppModel.self) private var model

    private var noun: String {
        switch metric.unit {
        case .count: metric == .naps ? "naps" : (metric == .diapers ? "changes" : "sessions")
        case .duration: metric.isPerSession ? "time per session" : "time"
        case .volume: "milk"
        }
    }

    private var sentence: String {
        guard let current else { return "Nothing logged in this range yet." }
        guard let previous, previous > 0 else { return "Nothing logged in \(range.previousPhrase) to compare with." }
        if abs(current - previous) / previous < 0.03 { return "About the same as \(range.previousPhrase)." }
        let fewer = metric.unit == .count ? "Fewer" : "Less"
        return "\(current > previous ? "More" : fewer) \(noun) than \(range.previousPhrase)."
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            if let current {
                let change = current - (previous ?? 0)
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: change >= 0 ? "arrow.up" : "arrow.down")
                        .font(Theme.Typeface.micro.weight(.bold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 22, height: 22)
                        .background(metric.seriesColor, in: .circle)
                    Text(metric.summary(abs(change), unit: model.volumeUnit))
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                }
            }
            Text(sentence)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.gutter)
        .accessibilityElement(children: .combine)
    }
}
