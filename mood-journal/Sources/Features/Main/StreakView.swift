import SwiftData
import SwiftUI

/// The first activity of the day. First a warm glowing screen with the clay flame and a giant
/// count over "day streak"; then the page turns white: Pip cheers under the flame at the top, then
/// this week, the note, and "I'll Show Up Tomorrow" pinned at the bottom.
struct StreakView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var checkIns: [CheckIn]
    @Query private var journals: [JournalEntry]
    @Query private var logs: [RoutineLog]
    @Query private var records: [TestRecord]
    @State private var settled = false
    @State private var arrived = false
    /// The count starts at yesterday's number and rolls to today's.
    @State private var counted = false
    @State private var rolled = false
    @ScaledMetric(relativeTo: .largeTitle) private var wordsLarge = 34.0
    @ScaledMetric(relativeTo: .title2) private var wordsSmall = 22.0
    let close: () -> Void

    var body: some View {
        let streak = Streak(days: StreakSource.days(checkIns: checkIns, journals: journals, logs: logs, tests: records))
        ZStack {
            // Solid under the glow, so the page behind never shows through.
            Theme.paper
                .ignoresSafeArea()
            RadialGradient(colors: [Theme.Tint.sun, Theme.gold.opacity(0.35), Theme.paper],
                           center: .center, startRadius: 20, endRadius: 520)
                .ignoresSafeArea()
                .opacity(settled ? 0 : 1)
            Theme.card
                .ignoresSafeArea()
                .opacity(settled ? 1 : 0)
            VStack(spacing: 0) {
                hero(streak)
                    .padding(.top, settled ? Theme.Spacing.xl : 0)
                    .frame(maxHeight: settled ? nil : .infinity)
                if settled {
                    details(streak)
                        .transition(.asymmetric(insertion: .identity, removal: .opacity))
                }
            }
        }
        .contentShape(.rect)
        .onTapGesture { settle() }
        .animation(Motion.respecting(reduceMotion, Motion.celebrate), value: settled)
        .animation(Motion.respecting(reduceMotion, Motion.celebrate), value: arrived)
        .sensoryFeedback(.success, trigger: arrived)
        .task {
            arrived = true
            try? await Task.sleep(for: Motion.beforeSettling)
            settle()
        }
        .task {
            try? await Task.sleep(for: Motion.beforeRoll)
            withAnimation(Motion.respecting(reduceMotion, Motion.celebrate)) { counted = true } completion: { rolled = true }
        }
        .accessibilityAddTraits(.isModal)
    }

    /// A tap skips the wait: then the count is there at once.
    private func settle() {
        counted = true
        rolled = true
        settled = true
    }

    /// The flame and the count: large and centred at first, small at the top once settled.
    private func hero(_ streak: Streak) -> some View {
        VStack(spacing: settled ? 0 : Theme.Spacing.xs) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Theme.Tint.sun, .clear], center: .center, startRadius: 0, endRadius: 110))
                    .frame(width: 220, height: 220)
                    .opacity(settled ? 1 : 0)
                Image("art-flame")
                    .resizable()
                    .scaledToFit()
                    .frame(height: settled ? Theme.Size.streakFlameSmall : Theme.Size.streakFlame)
                    .scaleEffect(arrived || reduceMotion ? 1 : 0.5)
                    .blur(radius: settled && !reduceMotion ? Motion.haze : 0)
                    .opacity(settled ? 0 : 1)
                    .accessibilityHidden(true)
                Image("pip-flame")
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.streakPip)
                    .scaleEffect(settled || reduceMotion ? 1 : 0.6)
                    .blur(radius: settled || reduceMotion ? 0 : Motion.haze)
                    .opacity(settled ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .frame(height: settled ? Theme.Size.streakPip : nil)
            // Settled, the count sits beside its words, never on the art. It is the same text in both
            // places, so it shrinks and moves there.
            let layout = settled
                ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs))
                : AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            layout {
                count(streak)
                    .modifier(GrowingType(size: settled ? 44 : 104, weight: .heavy))
                Text("day streak")
                    .foregroundStyle(Theme.flame)
                    .modifier(GrowingType(size: settled ? wordsSmall : wordsLarge, weight: .bold))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(streak.current) day streak")
    }

    private func count(_ streak: Streak) -> some View {
        Text("\(counted ? streak.current : max(streak.current - 1, 0))")
            .foregroundStyle(
                LinearGradient(colors: [Theme.gold, Theme.flame], startPoint: .top, endPoint: .bottom)
            )
            .shadow(color: Theme.paper, radius: 0, x: 2, y: 2)
            .shadow(color: Theme.paper, radius: 0, x: -2, y: -2)
            // The digits roll once. Later, when the text shrinks, they must not be taken for new ones.
            .contentTransition(rolled ? .identity : .numericText())
    }

    private func details(_ streak: Streak) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            weekBox(streak)
                .padding(.top, Theme.Spacing.lg)
                .reveal(1)
            VStack(spacing: Theme.Spacing.xs) {
                Text("\(Text(model.displayName).foregroundStyle(Theme.flame)), \(StreakConfig.title(streak.current))")
                    .foregroundStyle(Theme.ink)
                    .font(Theme.Typeface.heading)
                    .multilineTextAlignment(.center)
                Text(StreakConfig.message(streak.current))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .reveal(5)
            Spacer(minLength: Theme.Spacing.md)
            PrimaryButton(title: "I'll Show Up Tomorrow", color: Theme.flame, action: close)
                .reveal(8)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
    }

    /// This week; active days are filled with a check, today's label in flame, days to come step back.
    private func weekBox(_ streak: Streak) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(DayMath.week(containing: model.today).enumerated()), id: \.element) { offset, day in
                let isToday = day == model.today
                let done = streak.activeDays.contains(day)
                VStack(spacing: Theme.Spacing.xs - 2) {
                    StreakCheck(isDone: done, order: offset)
                    Text(day.formatted(.dateTime.weekday(.abbreviated)))
                        .font(Theme.Typeface.tiny.weight(isToday ? .bold : .medium))
                        .foregroundStyle(isToday ? Theme.flame : Theme.secondary)
                }
                .opacity(day > model.today ? 0.55 : 1)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, Theme.Spacing.md)
        .padding(.horizontal, Theme.Spacing.xs)
        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: \(DayMath.week(containing: model.today).count(where: streak.isActive)) of 7 days active")
    }
}
