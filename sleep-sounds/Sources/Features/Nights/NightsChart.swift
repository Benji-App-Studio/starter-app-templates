import SwiftUI

/// The last seven nights on the clock: a column per night with the clock running down the left,
/// each stretch of listening drawn where it happened and lit in its sounds' hues, the usual start
/// as a dashed line, and tonight's planned night as an outline until it plays. One VoiceOver
/// element with a summary, since the drawing itself is not navigable.
struct NightsChart: View {
    let bars: [NightBar]
    /// Tonight's outline while nothing has played yet tonight.
    let planned: NightWindow?
    let usualStart: Double?

    @ScaledMetric(relativeTo: .footnote) private var axisWidth = Theme.Size.skyAxis
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var range: SkyRange {
        SkyRange(windows: bars.flatMap(\.windows) + [planned].compactMap { $0 }, height: Theme.Size.skyHeight)
    }

    var body: some View {
        let range = range
        VStack(spacing: Theme.Spacing.xs) {
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                HourAxis(range: range, width: axisWidth)
                ZStack(alignment: .top) {
                    SkyGrid(range: range, usualStart: usualStart)
                    HStack(spacing: 0) {
                        ForEach(bars) { bar in
                            NightColumn(windows: bar.windows, planned: bar.isTonight ? planned : nil, range: range)
                        }
                    }
                }
                .frame(height: range.height)
            }
            HStack(spacing: Theme.Spacing.xs) {
                Color.clear
                    .frame(width: axisWidth, height: 1)
                HStack(spacing: 0) {
                    ForEach(bars) { bar in
                        Text(bar.night.formatted(.dateTime.weekday(dynamicTypeSize.isAccessibilitySize ? .narrow : .abbreviated)))
                            .font(bar.isTonight ? Theme.Typeface.caption.weight(.medium) : Theme.Typeface.caption)
                            .foregroundStyle(bar.isTonight ? Theme.accent : Theme.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        // Seven columns share the width with the clock labels; past this size they would crowd out
        // the nights. VoiceOver reads the summary, not the labels.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("When you listened, last 7 nights")
        .accessibilityValue(summary)
    }

    /// One sentence for VoiceOver: how many nights, the total, the longest, the usual start.
    private var summary: String {
        let listened = bars.filter { $0.minutes > 0 }
        guard let longest = listened.max(by: { $0.minutes < $1.minutes }) else {
            return "Nothing played in the last seven nights. Tonight is outlined from your timer."
        }
        let total = NightFormat.duration(Double(listened.reduce(0) { $0 + $1.minutes }) * 60)
        let day = longest.isTonight ? "tonight" : longest.night.formatted(.dateTime.weekday(.wide))
        let nights = listened.count == 1 ? "1 night" : "\(listened.count) nights"
        var sentence = "\(nights), \(total) in all. Longest \(day), \(NightFormat.duration(Double(longest.minutes) * 60))."
        if let usualStart, let reference = bars.last?.night {
            sentence += " Usually starts around \(NightSpan.clock(NightCalendar.date(at: usualStart, on: reference)))."
        }
        return sentence
    }
}
