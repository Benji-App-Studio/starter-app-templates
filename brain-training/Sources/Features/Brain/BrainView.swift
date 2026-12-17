import SwiftData
import SwiftUI

/// The Brain tab: the overall score and skill radar, a gauge per skill, the numbers, the twelve
/// achievements, recent rounds and self-check history. Settings sits behind the gear.
struct BrainView: View {
    @Query(sort: \GameResult.playedAt, order: .reverse) private var results: [GameResult]
    @Query private var workouts: [WorkoutDay]
    @Query(sort: \TestResult.takenAt, order: .reverse) private var tests: [TestResult]
    @Query private var unlocks: [AchievementUnlock]
    @State private var selected: Achievement?

    private var facts: ProgressFacts { ProgressFacts(results: results, workouts: workouts, tests: tests) }
    private var scores: [SkillCategory: Int] {
        Dictionary(uniqueKeysWithValues: SkillCategory.allCases.map { ($0, facts.skillScore($0)) })
    }
    private var overall: Int { scores.values.reduce(0, +) / max(1, scores.count) }

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Three badges a row; one at accessibility sizes, where each badge is a row of its own.
    private var badgeColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: typeSize.isAccessibilitySize ? 1 : 3)
    }
    /// Three gauges a row; one at accessibility sizes, where each gauge is a row of its own.
    private var gaugeColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: typeSize.isAccessibilitySize ? 1 : 3)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    header
                    if results.isEmpty {
                        emptyState
                    } else {
                        radarCard
                        LazyVGrid(columns: gaugeColumns, spacing: Theme.Spacing.lg) {
                            ForEach(SkillCategory.allCases) { category in
                                SkillGauge(category: category, score: scores[category] ?? 0)
                            }
                        }
                        .card(padding: Theme.Spacing.lg)
                    }
                    statsRow
                    achievements
                    if !results.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: "Recent games")
                            VStack(spacing: 0) {
                                ForEach(results.prefix(6)) { result in
                                    ResultRow(result: result, showsGame: true)
                                }
                            }
                            .card(padding: Theme.Spacing.xs)
                        }
                    }
                    if !tests.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: "Self-check history")
                            VStack(spacing: 0) {
                                ForEach(tests.prefix(6)) { test in
                                    TestHistoryRow(result: test)
                                }
                            }
                            .card(padding: Theme.Spacing.xs)
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .pageBackground()
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { _ in
                SettingsView()
            }
            .sheet(item: $selected) { achievement in
                AchievementDetailSheet(achievement: achievement,
                                       unlockedAt: unlocks.first { $0.achievementID == achievement.rawValue }?.unlockedAt)
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Your \(Text("brain").foregroundStyle(Theme.accent))")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            NavigationLink(value: "settings") {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(Theme.surface, in: .circle)
                    .contentShape(.circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Settings")
            .accessibilityIdentifier("open-settings")
        }
    }

    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .blocks, size: Theme.Size.stepArt)
            Text("Play a game to map your skills")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("Each skill fills in as your best scores climb towards Diamond.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.xl)
    }

    private var radarCard: some View {
        VStack(spacing: Theme.Spacing.sm) {
            scoreLayout {
                Text("Brain score")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.muted)
                if !typeSize.isAccessibilitySize {
                    Spacer()
                }
                HStack(alignment: .firstTextBaseline) {
                    Text("\(overall)")
                        .font(Theme.Typeface.score)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("brain-score")
                    Text("/ 100")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            SkillRadar(scores: scores)
        }
        .card(padding: Theme.Spacing.lg)
    }

    /// Label and score on one line; stacked at accessibility sizes so "Brain score" stays whole.
    private var scoreLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
    }

    /// Three stat tiles across; stacked rows at accessibility sizes so the labels keep whole words.
    private var statsLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
    }

    private var statLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
            : AnyLayout(VStackLayout(spacing: Theme.Spacing.xxs))
    }

    private var statsRow: some View {
        statsLayout {
            stat("Games", value: results.count, symbol: "gamecontroller.fill", color: Theme.accent)
            stat("Streak", value: facts.streak(), symbol: "flame.fill", color: Theme.gold)
            stat("Badges", value: unlocks.count, symbol: "rosette", color: SkillCategory.memory.color)
        }
    }

    private func stat(_ title: String, value: Int, symbol: String, color: Color) -> some View {
        statLayout {
            Image(systemName: symbol).foregroundStyle(color)
            Text(value, format: .number)
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: typeSize.isAccessibilitySize ? .leading : .center)
        .padding(.vertical, Theme.Spacing.md)
        .padding(.horizontal, typeSize.isAccessibilitySize ? Theme.Spacing.md : 0)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("stat-\(title.lowercased())")
    }

    private var achievements: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Achievements \(unlocks.count)/\(Achievement.allCases.count)")
            LazyVGrid(columns: badgeColumns, spacing: Theme.Spacing.lg) {
                ForEach(Achievement.allCases) { achievement in
                    let isOn = unlocks.contains { $0.achievementID == achievement.rawValue }
                    Button { selected = achievement } label: {
                        AchievementBadge(achievement: achievement, isUnlocked: isOn)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityIdentifier("badge-\(achievement.rawValue)")
                }
            }
            .card(padding: Theme.Spacing.lg)
        }
    }
}
