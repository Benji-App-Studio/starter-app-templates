import SwiftData
import SwiftUI

/// The bakery book: today, the streak and all time, a week of bars to leaf through, where the time
/// went by tag, and every batch of that week. Tapping a batch changes its tag.
struct BookView: View {
    @Environment(RoomStore.self) private var room
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \FocusSession.endedAt, order: .reverse) private var sessions: [FocusSession]
    @State private var week = 0
    @State private var picked: Date?
    @State private var tagging: FocusSession?

    var body: some View {
        let log = BakeryLog(sessions: sessions)
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                Text("BAKERY BOOK")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.onSky)
                    .minimumScaleFactor(Theme.Typeface.fit)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                if sessions.isEmpty {
                    empty
                } else {
                    HStack(spacing: Theme.Spacing.xs) {
                        BookStat(title: "TODAY", value: BakeryLog.length(BakeryLog.minutes(log.today)), symbol: "clock.fill")
                        BookStat(title: "STREAK", value: log.streak == 1 ? "1 DAY" : "\(log.streak) DAYS", symbol: "flame.fill")
                        BookStat(title: "ALL TIME", value: BakeryLog.length(log.totalMinutes), symbol: "birthday.cake.fill")
                    }
                    WeekChart(days: log.week(week), picked: $picked, canGoBack: canGoBack(log), canGoForward: week < 0) { step in
                        week += step
                        picked = nil
                    }
                    let shown = log.sessions(inWeek: week).filter { session in
                        picked.map { Calendar.current.isDate(session.endedAt, inSameDayAs: $0) } ?? true
                    }
                    if !shown.isEmpty {
                        TagShares(shares: BakeryLog.shares(of: shown))
                        batches(shown)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: week)
            .animation(Motion.step, value: picked)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            CloseButton { dismiss() }
                .padding(.vertical, Theme.Spacing.xs)
                .frame(maxWidth: .infinity)
                .background(alignment: .bottom) {
                    LinearGradient(colors: [Theme.skyBottom.opacity(0), Theme.skyBottom], startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
        }
        // Clear sky: the title and pages scroll where the clouds would be.
        .background(SkyBackground(clouds: false))
        .overlay {
            if let tagging {
                ZStack {
                    Theme.scrim.ignoresSafeArea().onTapGesture { self.tagging = nil }
                    TagCard(selected: tagging.tag.isEmpty ? nil : tagging.tag, onPick: retag, onClose: { self.tagging = nil })
                        .transition(Motion.cardTransition(reduceMotion: reduceMotion))
                }
                .transition(.opacity)
            }
        }
        .animation(Motion.card, value: tagging)
        .sensoryFeedback(.selection, trigger: week)
        .sensoryFeedback(.selection, trigger: picked)
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.md) {
            PetView(skin: room.skin, pose: .think, size: Theme.Size.pose)
            Text("THE FIRST PAGE IS STILL BLANK. LET'S BAKE A BATCH AND WRITE IT DOWN!")
                .font(Theme.Typeface.speech)
                .foregroundStyle(Theme.onSky)
                .multilineTextAlignment(.center)
            FocusBoardButton(title: "FOCUS!") { dismiss() }
        }
        .padding(.top, Theme.Spacing.section)
    }

    private func batches(_ shown: [FocusSession]) -> some View {
        SettingsSection(title: "BATCHES") {
            ForEach(shown) { session in
                BatchRow(session: session) { tagging = session }
            }
        }
    }

    /// Pages go back as far as the first batch.
    private func canGoBack(_ log: BakeryLog) -> Bool {
        guard let first = sessions.last?.endedAt, let start = log.week(week).first?.date else { return false }
        return first < start
    }

    private func retag(_ tag: String?) {
        tagging?.tag = tag ?? ""
        try? context.save()
        tagging = nil
    }
}
