import SwiftData
import SwiftUI

/// Growth: a gentle way in when things feel heavy (the overwhelm check-in), and how far you've come.
struct GrowthView: View {
    @Environment(AppModel.self) private var model
    @Query private var checkIns: [CheckIn]
    @Query private var journals: [JournalEntry]
    @Query private var logs: [RoutineLog]
    @Query private var records: [TestRecord]

    var body: some View {
        let streak = Streak(days: StreakSource.days(checkIns: checkIns, journals: journals, logs: logs, tests: records))
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.md) {
                        Image("pip-growth")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 220)
                            .accessibilityHidden(true)
                        Text("Feeling overwhelmed? We're here to help")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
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
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "How far you've come")
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                            stat("\(checkIns.count)", checkIns.count == 1 ? "mood card" : "mood cards", symbol: "face.smiling", tint: Theme.Tint.sun, ink: Theme.Tint.sunInk)
                            stat("\(journals.count)", journals.count == 1 ? "guided entry" : "guided entries", symbol: "book.fill", tint: Theme.Tint.rose, ink: Theme.Tint.roseInk)
                            stat("\(records.filter(\.isComplete).count)", records.filter(\.isComplete).count == 1 ? "test finished" : "tests finished", symbol: "checkmark.seal.fill", tint: Theme.plumTint, ink: Theme.plum)
                            stat("\(streak.best)", "best streak", symbol: "flame.fill", tint: Theme.Tint.sky, ink: Theme.flame)
                        }
                    }
                    Text("\(AppConfig.name) is for reflection, not a replacement for professional care. If you're struggling, please reach out to someone you trust or a local helpline.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(Theme.Spacing.gutter)
            }
            .paperBackground()
            .navigationTitle("Growth")
        }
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

    private func stat(_ value: String, _ label: String, symbol: String, tint: Color, ink: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol).foregroundStyle(ink)
            Text(value)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(fill: tint)
        .accessibilityElement(children: .combine)
    }
}
