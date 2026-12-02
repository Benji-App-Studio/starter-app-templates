import SwiftData
import SwiftUI

/// The sleep log: three numbers for the week, the week's listening, and every night with how it went.
struct NightsView: View {
    @Environment(AppModel.self) private var model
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
                if sessions.isEmpty {
                    EmptyNightView(
                        title: "No nights logged yet",
                        message: "Press play tonight. When the mix stops, the night lands here with how long it played.",
                        actionTitle: "Open the mixer"
                    ) { model.tab = .mix }
                    .padding(.top, Theme.Spacing.hero)
                } else {
                    NightsSummary(sessions: sessions)
                    NightsLog(sessions: sessions)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
    }
}
