import SwiftData
import SwiftUI

/// The first activity of the day. First a warm glowing screen with the clay flame and a giant
/// count over "day streak"; then the page turns white: the flame shrinks to the top, Pip peeks
/// over the week (starting today), the note, and "I'll Show Up Tomorrow" pinned at the bottom.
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
                    .accessibilityHidden(true)
            }
            .frame(height: settled ? 180 : nil)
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
                .overlay(alignment: .top) {
                    Image("pip-rest")
                        .resizable()
                        .scaledToFit()
                        .frame(height: Theme.Size.peekPip)
                        .offset(y: -Theme.Size.peekPip + Theme.Spacing.md)
                        .accessibilityHidden(true)
                }
                .padding(.top, Theme.Size.peekPip - Theme.Spacing.md)
            VStack(spacing: Theme.Spacing.xs) {
                Text("\(Text(model.displayName).foregroundStyle(Theme.flame)), you've started a streak!")
                    .foregroundStyle(Theme.ink)
                    .font(Theme.Typeface.heading)
                    .multilineTextAlignment(.center)
                Text("Build a habit of self-acceptance by showing up daily — skip a day, and your streak resets.")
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

    /// Seven boxes starting today; active days are filled with a check, today's label in flame.
    private func weekBox(_ streak: Streak) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { offset in
                let day = DayMath.start(Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now)
                let done = streak.activeDays.contains(day)
                VStack(spacing: Theme.Spacing.xs - 2) {
                    Image(systemName: "checkmark")
                        .font(.system(.footnote, weight: .heavy))
                        .foregroundStyle(done ? Color.white : .clear)
                        .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                        .background(done ? Theme.flame : Theme.card, in: .rect(cornerRadius: Theme.Radius.small - 4))
                    Text(day.formatted(.dateTime.weekday(.abbreviated)))
                        .font(Theme.Typeface.tiny.weight(.medium))
                        .foregroundStyle(offset == 0 ? Theme.flame : Theme.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, Theme.Spacing.md)
        .padding(.horizontal, Theme.Spacing.xs)
        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Today's streak week: \(streak.isActive(.now) ? "today done" : "today not done yet")")
    }
}
