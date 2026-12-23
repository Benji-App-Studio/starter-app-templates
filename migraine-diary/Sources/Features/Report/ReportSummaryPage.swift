import SwiftUI

/// Page one: who and when, the headline numbers, two charts and the most logged items.
struct ReportSummaryPage: View {
    let content: ReportContent

    private var stats: DiaryStats { content.stats }

    var body: some View {
        ReportPageFrame(page: 1, pageCount: content.pageCount) {
            VStack(alignment: .leading, spacing: Theme.Print.gapSection) {
                header
                band
                if stats.isEmpty {
                    Text("No attacks were recorded in this period.")
                        .font(Theme.Print.body)
                        .foregroundStyle(Theme.Print.muted)
                } else {
                    HStack(alignment: .top, spacing: Theme.Print.gapColumn) {
                        ReportBarChart(title: content.frequencyTitle, buckets: content.frequency)
                        ReportBarChart(title: "Days with medication per week", buckets: stats.weeklyMedicationDays)
                    }
                    HStack(alignment: .top, spacing: Theme.Print.gapColumn) {
                        ReportList(title: "Most logged possible triggers",
                                   lines: stats.topTriggers.prefix(6).map { ($0.name, "\($0.count)×") })
                        ReportList(title: "Most logged symptoms",
                                   lines: stats.topSymptoms.prefix(6).map { ($0.name, "\($0.count)×") })
                    }
                    HStack(alignment: .top, spacing: Theme.Print.gapColumn) {
                        ReportList(title: "Medication taken",
                                   lines: stats.medicationsUsed.prefix(6).map { ($0.name, "\($0.count)×") })
                        ReportList(title: "Marked as helpful by the patient",
                                   lines: stats.helpful.prefix(6).map { ($0.name, "\($0.helped) of \($0.rated)") },
                                   empty: "No ratings yet")
                    }
                    ReportList(title: "Where it hurt",
                               lines: stats.zones.prefix(5).map { ($0.name, "\($0.count)×") })
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Print.gapLine) {
            Text("Headache diary report")
                .font(Theme.Print.title)
                .foregroundStyle(Theme.Print.ink)
            if !content.name.isEmpty {
                Text(content.name)
                    .font(Theme.Print.name)
                    .foregroundStyle(Theme.Print.ink)
            }
            Text(content.rangeText)
                .font(Theme.Print.meta)
                .foregroundStyle(Theme.Print.muted)
            Text("Made on \(content.made.formatted(date: .long, time: .omitted)) from the patient's own entries")
                .font(Theme.Print.small)
                .foregroundStyle(Theme.Print.muted)
        }
    }

    private var band: some View {
        HStack(spacing: Theme.Print.gap) {
            ReportStat(value: "\(stats.count)", label: "Attacks recorded")
            ReportStat(value: "\(stats.attackDays.count)", label: "Days with an attack")
            ReportStat(value: "\(stats.medicationDays.count)", label: "Days with medication")
            ReportStat(value: stats.averagePain.map { $0.formatted(.number.precision(.fractionLength(1))) } ?? "–",
                       label: "Average pain (0–10)")
            ReportStat(value: stats.averageDuration.map(DurationText.short) ?? "–", label: "Average length")
        }
        .padding(Theme.Print.bandPadding)
        .background(Theme.Print.band, in: .rect(cornerRadius: Theme.Print.bandRadius))
    }
}
