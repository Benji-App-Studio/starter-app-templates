import SwiftData
import SwiftUI

/// "Achievements": every badge by group, gold when earned. Tapping one says what it is for and,
/// while it is locked, how far along the reader is.
struct AchievementsView: View {
    @Environment(AppModel.self) private var model
    @Query private var books: [Book]
    @Query private var sessions: [ReadingSession]
    @State private var picked: Achievement?

    private let columns = [GridItem(.adaptive(minimum: Theme.Size.badge + Theme.Spacing.lg), spacing: Theme.Spacing.sm, alignment: .top)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ForEach(Achievement.Group.allCases, id: \.self) { group in
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionLabel(title: group.rawValue)
                        LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                            ForEach(AchievementsConfig.all.filter { $0.group == group }) { achievement in
                                let isUnlocked = model.unlocked[achievement.id] != nil
                                Button {
                                    picked = achievement
                                } label: {
                                    VStack(spacing: Theme.Spacing.xs) {
                                        BadgeIcon(achievement: achievement, isUnlocked: isUnlocked)
                                        Text(achievement.title)
                                            .font(Theme.Typeface.label)
                                            .foregroundStyle(isUnlocked ? Theme.ink : Theme.muted)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(2)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .contentShape(.rect)
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityLabel("\(achievement.title), \(isUnlocked ? "unlocked" : "locked")")
                            }
                        }
                    }
                    .card()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $picked) { achievement in
            AchievementSheet(
                achievement: achievement,
                unlockedAt: model.unlocked[achievement.id],
                progress: AchievementCheck.value(
                    for: achievement.measure, books: books,
                    stats: ReadingStats(sessions: sessions, frozenDays: model.frozenDays)
                )
            )
        }
        .sensoryFeedback(.selection, trigger: picked)
    }
}
