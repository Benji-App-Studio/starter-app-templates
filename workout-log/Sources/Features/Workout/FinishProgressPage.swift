import SwiftUI

/// The last page after Finish: Kip, the level bar filling with this session's XP, an XP breakdown
/// that opens on tap, and today's quests.
struct FinishProgressPage: View {
    let workout: Workout
    /// All XP including this session.
    let totalXP: Int
    let quests: [Quest]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var filled = false
    @State private var showsBreakdown = false

    var body: some View {
        let gained = ProgressMath.xp(for: workout)
        let before = max(totalXP - gained, 0)
        let shown = filled ? totalXP : before
        let level = ProgressMath.level(forXP: shown)

        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Text("Your progression")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.onHero)
                    .padding(.top, Theme.Spacing.section)
                    .accessibilityAddTraits(.isHeader)

                Mascot(pose: .flex, size: Theme.Size.progressMascot, breathes: true)

                VStack(spacing: Theme.Spacing.xs) {
                    HStack {
                        Text("Lv. \(level)")
                            .contentTransition(.numericText())
                        Spacer()
                        Text("+\(gained) XP")
                            .foregroundStyle(Theme.carbs)
                    }
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    FillBar(value: ProgressMath.levelProgress(forXP: shown), tint: Theme.carbs,
                            height: Theme.Size.questBar, glossy: true)
                    Button {
                        withAnimation(Motion.panel) { showsBreakdown.toggle() }
                    } label: {
                        Label(showsBreakdown ? "Hide XP breakdown" : "Show XP breakdown",
                              systemImage: showsBreakdown ? "chevron.up" : "chevron.down")
                            .labelStyle(TrailingIconLabelStyle())
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    if showsBreakdown {
                        VStack(spacing: Theme.Spacing.xxs) {
                            ForEach(ProgressMath.xpParts(for: workout), id: \.label) { part in
                                HStack {
                                    Text(part.label)
                                    Spacer()
                                    Text("\(part.xp) XP").monospacedDigit()
                                }
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                            }
                        }
                        .padding(Theme.Spacing.sm)
                        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                        .transition(.opacity)
                    }
                }
                .padding(Theme.Spacing.md)
                .cardBackground()
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .strokeBorder(Theme.carbs, lineWidth: Theme.Size.selectBorder)
                }

                if !quests.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        Label("Today's quests", systemImage: "flag.checkered")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.gold)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.tapTarget, alignment: .leading)
                        ForEach(quests) { quest in
                            TableDivider()
                            QuestProgressRow(quest: quest)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardBackground()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .task {
            try? await Task.sleep(for: Motion.xpFillDelay)
            withAnimation(reduceMotion ? Motion.quick : Motion.fill) { filled = true }
        }
    }
}
