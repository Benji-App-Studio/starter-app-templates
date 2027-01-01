import SwiftData
import SwiftUI

/// The first run. One sheet stays on the press from the first page to the last, and every answer
/// changes it. At the end it is the person's first habit.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var step = OnboardingStep.welcome
    @State private var draft = FirstRunDraft()
    /// Days printed on the trial sheet. They are only for trying and never reach the app.
    @State private var trialDays = 0
    @State private var welcomeDays = 0.0
    @State private var height: CGFloat = 800
    @State private var isAsking = false
    @FocusState private var isTyping: Bool

    private static let trialLength = 3
    private static let welcomeSheet = PrintSheet(icon: "habit-heart", ink: .coral, ground: .butter, layout: .sun)
    private static let trialSheet = PrintSheet(icon: "habit-plant", ink: .mint, ground: .rose, layout: .full)

    var body: some View {
        VStack(spacing: 0) {
            OnboardingBar(step: step) { move(by: -1) }
            ScrollViewReader { scroller in
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        press
                        ZStack(alignment: .top) {
                            page
                                .id(step)
                                .transition(Motion.words(reduceMotion: reduceMotion))
                        }
                        .inked(1)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xs)
                    .padding(.bottom, Theme.Spacing.lg)
                    .id("top")
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: step) { scroller.scrollTo("top", anchor: .top) }
            }
            footer.inked(2)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { new in
            // The keyboard must not make the sheet jump.
            if !isTyping { height = new }
        }
        .background(Theme.background)
        .sensoryFeedback(.impact(weight: .light), trigger: step)
        .sensoryFeedback(.impact(weight: .medium), trigger: trialDays) { old, new in new > old }
        .task {
            try? await Task.sleep(for: .milliseconds(450))
            welcomeDays = Double(PrintSheet.length)
        }
    }

    // MARK: The sheet

    private var sheet: PrintSheet {
        switch step {
        case .welcome: Self.welcomeSheet
        case .trial: Self.trialSheet
        case .goal: goalSheet
        default: draft.preset == nil && !draft.isOwn ? goalSheet : draft.sheet
        }
    }

    private var goalSheet: PrintSheet {
        let goal = Goal.allCases.first(where: draft.goals.contains)
        return PrintSheet(icon: goal?.icon ?? "habit-heart", ink: goal?.ink ?? .coral, ground: goal?.ink.grounds[0] ?? .butter, layout: .sun)
    }

    /// How many days of ink the sheet shows. Questions show a light print of what was chosen, the plan
    /// shows the finished one.
    private var sheetDays: Double {
        switch step {
        case .welcome: welcomeDays
        case .trial: Double(trialDays)
        case .goal: draft.goals.isEmpty ? 0 : 7
        case .first: draft.preset == nil && !draft.isOwn ? 0 : 7
        case .days, .time, .stops, .ink: 7
        case .plan, .reminder: Double(PrintSheet.length)
        }
    }

    private var sheetSide: CGFloat {
        // With very large text the words need the room.
        let height = typeSize.isAccessibilitySize ? height * 0.65 : height
        return switch step {
        case .welcome, .trial: min(390, height * 0.45)
        case .ink, .plan: min(250, height * 0.31)
        case .goal: min(168, height * 0.17)
        default: min(168, height * 0.2)
        }
    }

    private var press: some View {
        PressView(sheet: sheet, days: sheetDays)
            .padding(Theme.Size.margin)
            .sheetOfPaper()
            .frame(width: sheetSide, height: sheetSide)
            .contentShape(.rect)
            .onTapGesture { if step == .trial { printTrialDay() } }
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { model.places.firstRun = $0 }
            .animation(Motion.unlessReduced(Motion.sheet, reduceMotion), value: sheetSide)
    }

    // MARK: The pages

    private var page: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.opacity)
            }
            .fixedSize(horizontal: false, vertical: true)
            choices
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var title: String {
        step == .trial && trialDays >= Self.trialLength ? "Three days are on it" : step.title
    }

    private var message: String {
        switch step {
        case .trial where trialDays >= Self.trialLength:
            "\(PrintSheet.length - Self.trialLength) more, and it would hang on your wall. Now your own."
        case .trial where trialDays > 0:
            "\(trialDays) of \(Self.trialLength). Tap again."
        case .plan: planMessage
        default: step.message
        }
    }

    private var planMessage: String {
        guard let day = draft.finishDay(from: model.today) else { return "" }
        return "Your first print, done on \(day.start.formatted(.dateTime.weekday(.wide).month(.wide).day())) if you miss no day."
    }

    @ViewBuilder
    private var choices: some View {
        switch step {
        case .welcome, .trial: EmptyView()
        case .goal:
            OnboardingChoices(options: Goal.allCases, title: \.title, isMultiple: true, isSelected: draft.goals.contains) {
                draft.goals.formSymmetricDifference([$0])
            }
        case .first: FirstHabitChoices(draft: $draft, isTyping: $isTyping)
        case .days:
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                WeekdayPicker(days: $draft.days, ink: draft.color)
                FlowLayout {
                    ForEach([Weekdays.everyDay, Weekdays.workdays, Weekdays.weekends], id: \.self) { days in
                        Chip(title: Weekdays.describe(days), isSelected: draft.days == days) { draft.days = days }
                    }
                }
            }
        case .time:
            OnboardingChoices(options: [TimeOfDay.morning, .afternoon, .evening, .anytime], title: \.title, isSelected: { draft.time == $0 }) { draft.time = $0 }
        case .stops:
            OnboardingChoices(options: Obstacle.allCases, title: \.title, isSelected: { draft.obstacle == $0 }) { draft.obstacle = $0 }
        case .ink:
            EditorInks(selection: $draft.ink.or(draft.color))
                .sensoryFeedback(.selection, trigger: draft.ink)
        case .plan: FirstPlan(draft: draft)
        case .reminder: ReminderPreview(habitName: draft.name, time: (draft.time ?? .anytime).clock.formatted)
        }
    }

    // MARK: Moving on

    private var footer: some View {
        VStack(spacing: 0) {
            PrimaryButton(title: button, isLoading: isAsking, isEnabled: canContinue, action: advance)
            if step == .reminder {
                QuietButton(title: "Not now") { finish(reminder: nil) }
                    .disabled(isAsking)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.background)
    }

    private var button: String {
        step == .trial && trialDays < Self.trialLength ? "Print day \(trialDays + 1)" : step.button
    }

    private var canContinue: Bool {
        switch step {
        case .goal: !draft.goals.isEmpty
        case .first: !draft.name.isEmpty
        case .days: !draft.days.isEmpty
        case .time: draft.time != nil
        case .stops: draft.obstacle != nil
        default: true
        }
    }

    private func advance() {
        isTyping = false
        switch step {
        case .trial where trialDays < Self.trialLength: printTrialDay()
        case .reminder: Task { await askForReminders() }
        default: move(by: 1)
        }
    }

    private func printTrialDay() {
        guard trialDays < Self.trialLength else { return }
        withAnimation(Motion.quick) { trialDays += 1 }
    }

    private func move(by delta: Int) {
        let steps = OnboardingStep.allCases
        guard let index = steps.firstIndex(of: step), steps.indices.contains(index + delta) else { return }
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { step = steps[index + delta] }
    }

    private func askForReminders() async {
        isAsking = true
        let isAllowed = await ReminderScheduler.requestPermission()
        isAsking = false
        model.remindersEnabled = isAllowed
        // The time is kept either way, so turning notifications on later is enough.
        finish(reminder: (draft.time ?? .anytime).clock)
    }

    private func finish(reminder: ClockTime?) {
        model.answers.merge(draft.answers) { $1 }
        HabitActions.insert(draft.makeHabit(reminder: reminder), in: context)
        model.onboardingDone = true
    }
}
