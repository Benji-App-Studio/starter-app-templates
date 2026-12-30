import SwiftData
import SwiftUI

/// Every award, earned ones in color. A tap shows how to earn it, or the date and a card to share.
struct AwardsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var sessions: [WorkoutSession]
    @Query private var earned: [EarnedAward]
    @State private var shown: Award?

    var body: some View {
        let best = Trainer(model: model, sessions: sessions).streak.best
        let dates = Dictionary(earned.map { ($0.award, $0.earnedAt) }, uniquingKeysWith: min)
        ScrollView {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xl) {
                ForEach(Award.allCases) { award in
                    let isEarned = dates[award.rawValue] != nil
                    Button { shown = award } label: {
                        VStack(spacing: Theme.Spacing.xs) {
                            AwardBadge(award: award, isEarned: isEarned)
                                .frame(maxWidth: 120)
                            VStack(spacing: 2) {
                                Text(award.title)
                                    .font(Theme.Typeface.callout.weight(.semibold))
                                    .foregroundStyle(isEarned ? Theme.ink : Theme.secondary)
                                Text(dates[award.rawValue].map { $0.formatted(.dateTime.day().month()) }
                                     ?? award.progressText(award.count(in: sessions, bestStreak: best)))
                                    .font(Theme.Typeface.caption.monospacedDigit())
                                    .foregroundStyle(Theme.secondary)
                            }
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(isEarned ? "Earned" : "Not earned yet")
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Awards")
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $shown) { award in
            AwardSheet(award: award, earnedAt: dates[award.rawValue], count: award.count(in: sessions, bestStreak: best))
        }
    }

    /// Three in a row; one or two at the largest text, so no word breaks.
    private var columns: [GridItem] {
        let count = typeSize >= .accessibility3 ? 1 : typeSize.isAccessibilitySize ? 2 : 3
        return Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md, alignment: .top), count: count)
    }
}
