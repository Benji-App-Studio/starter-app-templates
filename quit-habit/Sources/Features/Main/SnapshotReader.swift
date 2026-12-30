import SwiftData
import SwiftUI

/// Reads every logged row once and hands the content the quit math and goal snapshot,
/// refreshed each second so the timer and money tick. Out of sight it rests.
struct SnapshotReader<Content: View>: View {
    @Environment(AppModel.self) private var model
    @Query private var slips: [Slip]
    @Query private var substitutes: [Substitute]
    @Query private var cravings: [CravingLog]
    @Query private var checkIns: [CheckIn]
    @Query private var breaths: [BreathSession]
    @Query private var reads: [ArticleRead]
    @Query private var trophies: [TrophyUnlock]
    @Environment(\.isInFront) private var isInFront
    var tick: Duration = .seconds(1)
    @ViewBuilder let content: (QuitMath, ProgressSnapshot) -> Content

    var body: some View {
        TimelineView(TickSchedule(interval: tick.timeInterval, isRunning: isInFront)) { context in
            let math = Tally.math(profile: model.profile, slips: slips, substitutes: substitutes, now: context.date)
            let snapshot = Tally.snapshot(math: math, cravings: cravings, checkIns: checkIns.count,
                                          breaths: breaths.count, articles: reads.count, trophies: trophies.count)
            content(math, snapshot)
        }
    }
}
