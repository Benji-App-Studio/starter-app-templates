import SwiftData
import SwiftUI

/// The sleep log: three numbers for the week, the week on the clock, and every night with how it
/// went. Empty, it keeps the same shape: dashes, the chart's frame with tonight outlined, and a
/// slot that opens tonight's mix.
struct NightsView: View {
    @Query(NightsView.recent) private var sessions: [NightSession]

    /// The newest 60 nights, as the original template kept.
    private static var recent: FetchDescriptor<NightSession> {
        var descriptor = FetchDescriptor<NightSession>(sortBy: [SortDescriptor(\.startedAt, order: .reverse)])
        descriptor.fetchLimit = 60
        return descriptor
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                ScreenTitle(title: "Nights")
                NightsSummary(sessions: sessions)
                if !sessions.isEmpty {
                    NightsLog(sessions: sessions)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
    }
}
