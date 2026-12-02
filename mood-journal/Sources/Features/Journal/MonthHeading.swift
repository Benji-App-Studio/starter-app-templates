import SwiftUI

/// The head of a month in the Journal: its name in the serif, how many days were written, and the
/// month's moods as a strip. VoiceOver reads it as one heading with the mix.
struct MonthHeading: View {
    let month: EntryMonth

    var body: some View {
        let count = month.entries.count
        let name = DayKey.monthName(month.id)
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionLabel(title: name, detail: "\(count) \(count == 1 ? "day" : "days")")
            MonthMoodStrip(counts: month.counts)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isHeader)
        .accessibilityLabel("\(name), \(count) \(count == 1 ? "day" : "days")")
        .accessibilityValue(mix)
    }

    private var mix: String {
        let counts = month.counts
        return Mood.allCases.reversed()
            .compactMap { mood in counts[mood].map { "\($0) \(mood.label.lowercased())" } }
            .formatted(.list(type: .and))
    }
}
