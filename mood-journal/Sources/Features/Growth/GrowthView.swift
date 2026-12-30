import SwiftData
import SwiftUI

/// Growth: Pip's plant, how far you've come, and a gentle way in when things feel heavy (the
/// overwhelm check-in).
struct GrowthView: View {
    @Environment(AppModel.self) private var model
    @Query private var checkIns: [CheckIn]
    @Query private var journals: [JournalEntry]
    @Query private var logs: [RoutineLog]
    @Query private var records: [TestRecord]

    var body: some View {
        let streak = Streak(days: StreakSource.days(checkIns: checkIns, journals: journals, logs: logs, tests: records))
        let finished = records.filter(\.isComplete).count
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.section) {
                    TabTitle("Growth")
                        .padding(.bottom, -Theme.Spacing.md)
                    PlantCard(stage: PlantStage(activeDays: streak.activeDays.count))
                        .reveal(0)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "How far you've come")
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                            stat(checkIns.count, one: "mood card", many: "mood cards", symbol: "face.smiling",
                                 tint: Theme.Tint.sun, ink: Theme.Tint.sunInk)
                            stat(journals.count, one: "guided entry", many: "guided entries", symbol: "book.fill",
                                 tint: Theme.Tint.rose, ink: Theme.Tint.roseInk)
                            stat(finished, one: "test finished", many: "tests finished", symbol: "checkmark.seal.fill",
                                 tint: Theme.plumTint, ink: Theme.plum)
                            stat(streak.best, one: "day, your best streak", many: "days, your best streak", symbol: "flame.fill",
                                 tint: Theme.Tint.sky, ink: Theme.flame)
                        }
                    }
                    .reveal(2)
                    overwhelmCard
                        .reveal(4)
                    Text("\(AppConfig.name) is for reflection, not a replacement for professional care. If you're struggling, please reach out to someone you trust or a local helpline.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .paperBackground()
            .statusBarStrip()
            .toolbarVisibility(.hidden, for: .navigationBar)
        }
    }

    private var overwhelmCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Feeling overwhelmed?")
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                bullet("Name what's been weighing on you", symbol: "text.bubble.fill")
                bullet("See how it changes as you check in", symbol: "chart.line.uptrend.xyaxis")
                bullet("Find small, kind ways to ease it", symbol: "leaf.fill")
            }
            PrimaryButton(title: "Take Assessment") {
                if let test = TestCatalog.test("overwhelm") { model.open(test) }
            }
        }
        .card(padding: Theme.Spacing.lg)
    }

    private func bullet(_ text: String, symbol: String) -> some View {
        Label {
            Text(text).foregroundStyle(Theme.ink)
        } icon: {
            Image(systemName: symbol).foregroundStyle(Theme.accent)
        }
        .font(Theme.Typeface.callout)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func stat(_ value: Int, one: String, many: String, symbol: String, tint: Color, ink: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol).foregroundStyle(ink)
            Text("\(value)")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(value == 1 ? one : many)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.ink.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(fill: tint)
        .accessibilityElement(children: .combine)
    }
}
