import SwiftUI

/// After the first lesson of a day: "Nice job! Now let's build a habit", the flame with the streak
/// and this week, then "Commit to learning!" with a goal. The habit and goal pages show only until
/// a goal is picked; later days show just the flame.
struct StreakFlowView: View {
    let streak: Int
    let week: [(date: Date, practiced: Bool)]
    let onDone: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page: Page = .flame
    @State private var goal = 14
    @State private var lit = false

    enum Page: Hashable {
        case habit, flame, goal
    }

    private var needsGoal: Bool { model.streakGoal == 0 }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                Group {
                    switch page {
                    case .habit: habit
                    case .flame: flame
                    case .goal: goalPicker
                    }
                }
                .id(page)
                .transition(Motion.pageTransition(reduceMotion: reduceMotion))
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.section)
            }
            .scrollBounceBehavior(.basedOnSize)
            PrimaryButton(title: page == .goal ? "Commit to \(goal) days" : "Continue", action: advance)
                .accessibilityIdentifier("streak-continue")
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: page)
        .sensoryFeedback(.selection, trigger: goal)
        .sensoryFeedback(.success, trigger: lit)
        .onAppear { page = needsGoal ? .habit : .flame }
    }

    private var habit: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Image(systemName: "hands.clap.fill")
                .font(.system(size: Theme.Size.badge * 0.8))
                .foregroundStyle(Theme.gold)
                .neonGlow(Theme.gold)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.sm) {
                Text("Nice job!")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("Now let's build a habit of practicing every day.")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var flame: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Image("ArtFlame")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.badge * 1.5, height: Theme.Size.badge * 1.5)
                .scaleEffect(lit ? 1 : 0.6)
                .opacity(lit ? 1 : 0.3)
                .neonGlow(Theme.ember, radius: Theme.glowRadius * 2, isOn: lit)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text("\(streak)")
                    .font(Theme.Typeface.bigNumber)
                    .foregroundStyle(LinearGradient(colors: [Theme.gold, Theme.ember], startPoint: .top, endPoint: .bottom))
                    .contentTransition(.numericText())
                Text(streak == 1 ? "day streak" : "days streak")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ember)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("streak-count")
            WeekStrip(week: week)
            Text("Daily practice builds the streak, the streak builds the skill.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear {
            withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) { lit = true }
        }
    }

    private var goalPicker: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text("Commit to learning!")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(StreakGoal.all) { option in
                    Button { goal = option.days } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            Image(systemName: "flame.fill")
                                .foregroundStyle(goal == option.days ? Theme.ember : Theme.muted)
                            Text("\(option.days) days")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Spacer(minLength: Theme.Spacing.xs)
                            Text(option.label)
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(goal == option.days ? Theme.ember : Theme.muted)
                            CheckMark(isOn: goal == option.days)
                        }
                        .padding(Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(goal == option.days ? Theme.emberDeep : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.row)
                                .stroke(goal == option.days ? Theme.ember : Theme.hairline, lineWidth: Theme.Stroke.selected)
                        }
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(goal == option.days ? .isSelected : [])
                    .accessibilityIdentifier("goal-\(option.days)")
                }
            }
            .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: goal)
            Label("A daily goal makes it easier to keep playing.", systemImage: "chart.line.uptrend.xyaxis")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.success)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func advance() {
        switch page {
        case .habit:
            page = .flame
        case .flame:
            if needsGoal { page = .goal } else { onDone() }
        case .goal:
            model.streakGoal = goal
            onDone()
        }
    }
}
