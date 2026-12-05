import Charts
import SwiftData
import SwiftUI

/// The cycle report: cycle lengths over time, an insight, every logged period, and an export you can
/// share with a doctor (Pro).
struct CycleReportView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \DayLog.day) private var logs: [DayLog]

    var body: some View {
        let math = CycleMath(logs: logs, model: model)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Cycle length")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    if math.cycleLengths.isEmpty {
                        Text("Two logged periods make the first full cycle.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    } else {
                        CycleChart(periods: math.periods, average: math.averageCycle)
                    }
                    Text(CycleReport.insight(math: math))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .padding(Theme.Spacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
                }
                .card()

                VStack(alignment: .leading, spacing: 0) {
                    Text("History")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .padding(.bottom, Theme.Spacing.xs)
                    if math.periods.isEmpty {
                        Text("No periods logged yet.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    ForEach(Array(math.periods.enumerated().reversed()), id: \.offset) { index, span in
                        if index < math.periods.count - 1 { Divider().overlay(Theme.hairline) }
                        HistoryRow(span: span, cycleLength: index < math.cycleLengths.count ? math.cycleLengths[index] : nil)
                    }
                }
                .card()

                if model.isPro {
                    ShareLink(item: CycleReport.text(math: math, logs: logs)) {
                        exportLabel
                    }
                    .buttonStyle(PressStyle())
                } else {
                    Button {
                        model.presentPaywall(.report)
                    } label: {
                        exportLabel
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.background)
        .navigationTitle("Cycle report")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var exportLabel: some View {
        Label(model.isPro ? "Export for my doctor" : "Export for my doctor (Pro)", systemImage: model.isPro ? "square.and.arrow.up" : "lock.fill")
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            .background(Theme.accent, in: .capsule)
    }
}
