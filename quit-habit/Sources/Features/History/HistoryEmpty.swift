import SwiftUI

/// History before the first run keeps its shape: the total and its empty runs strip, the week's
/// chart frame on its baseline, and the attempts list whose first row is the way to start.
struct HistoryEmpty: View {
    @State private var today = Date.now
    @State private var showsStart = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    Masthead(title: "History")
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text("Time free in all")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(Theme.accentInk)
                            Text("Every run adds to one total here, slips included.")
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.secondary)
                        }
                        .accessibilityElement(children: .combine)
                        EmptyTimeline()
                    }
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionTitle(title: "Cravings, last \(HistorySummary.chartDays) days")
                    CravingsEmpty(days: HistorySummary(attempts: [], cravings: [], now: today).days, onCraving: nil)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionTitle(title: "Attempts")
                    OpenMarkerRow(
                        title: "Start my counter",
                        detail: "Your first run. It stays here with its dates and totals, even after a slip.",
                        action: openStart
                    )
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .sheet(isPresented: $showsStart) {
            StartSheet()
        }
    }

    private func openStart() {
        showsStart = true
    }
}
