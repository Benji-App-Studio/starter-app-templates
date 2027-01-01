import SwiftData
import SwiftUI

/// Every mood: the line over a week or a month and how often each one came by (Pro), then the list.
struct MoodsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @State private var range: MoodChartRange = .week
    @State private var logging: Mood?

    private var recent: [MoodEntry] { moods.filter { model.today - Day($0.date) < range.days } }

    /// The line has one point a day: the last mood of that day, oldest first.
    private var daily: [MoodEntry] {
        var seen = Set<Day>()
        return recent.filter { seen.insert(Day($0.date)).inserted }.reversed()
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Theme.Spacing.md) {
                if moods.isEmpty {
                    empty
                } else if model.entitled {
                    ranges
                    MoodLine(moods: daily, range: range).id(range)
                    counts
                } else {
                    locked
                }
                if !moods.isEmpty { records }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .navigationTitle("Moods")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Log a mood", systemImage: "plus") { logging = .good }
            }
        }
        .sheet(item: $logging) { MoodPickerSheet(mood: $0) }
        .sensoryFeedback(.selection, trigger: range)
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.md) {
            DotView(mood: .curious, size: 120)
            Text("No moods yet")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            Text("Tap a face at the end of Today. It takes two taps.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            PrimaryButton(title: "Log a mood") { logging = .good }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.section)
    }

    private var locked: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Your moods as a line")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text("See how a week or a month moved, and which moods came by most.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            ProButton(title: "Open with Pro") { model.paywallRequest = .moodChart }
        }
        .card()
    }

    private var ranges: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(MoodChartRange.allCases) { item in
                Chip(title: item.title, isSelected: range == item) { range = item }
            }
        }
    }

    private var counts: some View {
        let counts = Mood.allCases.map { mood in (mood: mood, count: recent.filter { $0.mood == mood }.count) }.filter { $0.count > 0 }
        let most = counts.map(\.count).max() ?? 1
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("How often")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if counts.isEmpty {
                Text("No moods in this time.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(counts, id: \.mood) { item in
                    VStack(spacing: 6) {
                        LevelDot(level: Double(item.count) / Double(most), ink: item.mood.ink.ink, size: 46)
                            .overlay {
                                Text(item.count, format: .number)
                                    .font(Theme.Typeface.captionStrong)
                                    .foregroundStyle(item.count * 3 > most ? item.mood.ink.onInk : Theme.ink)
                            }
                        Text(item.mood.title)
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(item.mood.title)
                    .accessibilityValue(item.count == 1 ? "1 time" : "\(item.count) times")
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .card()
    }

    @ViewBuilder
    private var records: some View {
        Text("All moods")
            .font(Theme.Typeface.heading)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, Theme.Spacing.xs)
        LazyVStack(spacing: 0) {
            ForEach(moods) { entry in
                MoodRecord(entry: entry) {
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { HabitActions.delete(entry, in: context) }
                }
                .overlay(alignment: .top) {
                    if entry.id != moods.first?.id { Theme.hairline.frame(height: 1) }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
