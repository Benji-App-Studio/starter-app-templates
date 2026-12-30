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
    let close: () -> Void

    var body: some View {
        let streak = Streak(days: StreakSource.days(checkIns: checkIns, journals: journals, logs: logs, tests: records))
        ZStack {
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
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .contentShape(.rect)
        .onTapGesture { settled = true }
        .animation(Motion.respecting(reduceMotion, Motion.celebrate), value: settled)
        .animation(Motion.respecting(reduceMotion, Motion.celebrate), value: arrived)
        .sensoryFeedback(.success, trigger: arrived)
        .task {
            arrived = true
            try? await Task.sleep(for: .seconds(1.6))
            settled = true
        }
        .accessibilityAddTraits(.isModal)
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
                    .opacity(settled ? 0 : 1)
                    .accessibilityHidden(true)
                Image("pip-flame")
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.streakPip)
                    .scaleEffect(settled || reduceMotion ? 1 : 0.6)
                    .opacity(settled ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .frame(height: settled ? Theme.Size.streakPip : nil)
            if settled {
                // Settled: the count sits beside its words, never on the art.
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    count(streak, size: 44)
                    Text("day streak")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundStyle(Theme.flame)
                }
            } else {
                count(streak, size: 104)
                Text("day streak")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundStyle(Theme.flame)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(streak.current) day streak")
    }

    private func count(_ streak: Streak, size: CGFloat) -> some View {
        Text("\(streak.current)")
            .font(.system(size: size, weight: .heavy, design: .rounded))
            .foregroundStyle(
                LinearGradient(colors: [Theme.gold, Theme.flame], startPoint: .top, endPoint: .bottom)
            )
            .shadow(color: .white, radius: 0, x: 2, y: 2)
            .shadow(color: .white, radius: 0, x: -2, y: -2)
            .contentTransition(.numericText())
    }

    private func details(_ streak: Streak) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            weekBox(streak)
                .padding(.top, Theme.Spacing.lg)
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
            Spacer(minLength: Theme.Spacing.md)
            PrimaryButton(title: "I'll Show Up Tomorrow", color: Theme.flame, action: close)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
    }

    /// This week; active days are filled with a check, today's label in flame, days to come step back.
    private func weekBox(_ streak: Streak) -> some View {
        HStack(spacing: 0) {
            ForEach(DayMath.week(containing: model.today), id: \.self) { day in
                let isToday = day == model.today
                let done = streak.activeDays.contains(day)
                VStack(spacing: Theme.Spacing.xs - 2) {
                    Image(systemName: "checkmark")
                        .font(.system(.footnote, weight: .heavy))
                        .foregroundStyle(done ? Color.white : .clear)
                        .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                        .background(done ? Theme.flame : Theme.card, in: .rect(cornerRadius: Theme.Radius.small - 4))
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
