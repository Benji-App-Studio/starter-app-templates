import SwiftData
import SwiftUI

/// Badges for goals, streaks, big days and lifetime steps, plus a way into challenges.
struct AwardsView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(Profile.self) private var profile
    @Query private var days: [DayActivity]
    @State private var selected: AwardStatus?

    private var calendar: Calendar { DateMath.calendar(weekStartsMonday: profile.weekStartsMonday) }

    var body: some View {
        let statuses = AwardBook.statuses(index: ActivityIndex(days: days), goal: profile.stepGoal, calendar: calendar)
        let byID = Dictionary(uniqueKeysWithValues: statuses.map { ($0.id, $0) })
        let earned = statuses.filter(\.isEarned)
        let recent = earned.sorted { ($0.history.first ?? $0.earnedOn ?? .distantPast) > ($1.history.first ?? $1.earnedOn ?? .distantPast) }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    summary(earned: earned.count, total: statuses.count)
                    NavigationLink {
                        ChallengesView()
                    } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            if !dynamicTypeSize.isAccessibilitySize {
                                Mascot(pose: .flag, size: Theme.Size.mascotTiny)
                            }
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text("Challenges")
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                Text("Set yourself a week or a month to beat.")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                            }
                            Spacer(minLength: Theme.Spacing.xs)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Theme.muted)
                        }
                        .card()
                    }
                    .buttonStyle(CardPressStyle())

                    if !recent.isEmpty {
                        SectionHeader(title: "Recent")
                        ScrollView(.horizontal) {
                            HStack(spacing: Theme.Spacing.md) {
                                ForEach(recent.prefix(6)) { status in
                                    tile(status).frame(width: Theme.Size.badgeTile)
                                }
                            }
                            .padding(.vertical, Theme.Spacing.xs)
                        }
                        .scrollIndicators(.hidden)
                    }

                    ForEach(AwardCatalog.sections) { section in
                        SectionHeader(title: section.title)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 3),
                                  spacing: Theme.Spacing.lg) {
                            ForEach(section.awards) { award in
                                if let status = byID[award.id] { tile(status) }
                            }
                        }
                        .card(padding: Theme.Spacing.md)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .navigationTitle("Awards")
            .sheet(item: $selected) { AwardDetailSheet(status: $0) }
            .sensoryFeedback(.selection, trigger: selected?.id)
        }
    }

    private func tile(_ status: AwardStatus) -> some View {
        Button { selected = status } label: { AwardTile(status: status) }
            .buttonStyle(PressStyle())
    }

    private func summary(earned: Int, total: Int) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("\(earned) of \(total)")
                    .font(Theme.Typeface.title)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                Text("awards earned")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                Meter(value: total > 0 ? Double(earned) / Double(total) : 0, tint: Theme.Tier.gold)
                    .padding(.top, Theme.Spacing.xs)
            }
            Mascot(pose: .trophy, size: Theme.Size.mascotSmall)
        }
        .card()
    }
}
