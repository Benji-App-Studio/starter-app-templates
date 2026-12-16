import SwiftData
import SwiftUI

/// Eleven steps that end with a real plan on the timeline: wake time, bedtime, a first task with
/// its time, length and color, then a summary. Skip jumps to the summary with the defaults.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var step: OnboardingStep = .welcome
    @State private var tomorrow = false
    @State private var wake = 7 * 60
    @State private var bed = 23 * 60
    @State private var draft = TaskDraft()
    @State private var showsDuration = false
    @State private var asksTheme = false
    @State private var showsNotifications = false

    var body: some View {
        ZStack {
            if step.isIntro {
                IntroPage(step: step) {
                    go(to: OnboardingStep(rawValue: step.rawValue + 1) ?? .start)
                } onSkip: {
                    go(to: .start)
                }
                .id(step)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                questions
                    .transition(.opacity)
            }
        }
        .tint(stepTint)
        .sensoryFeedback(.selection, trigger: step)
        .sheet(isPresented: $showsDuration) {
            DurationSheet(duration: $draft.duration)
        }
        .sheet(isPresented: $showsNotifications) {
            NotificationPrompt(taskTitle: draft.trimmedTitle.isEmpty ? "Rise and Shine" : draft.trimmedTitle,
                               taskTime: draft.canSave ? TimeText.span(draft.startMinute, draft.startMinute + draft.duration)
                                                       : TimeText.clock(wake)) {
                finish()
            }
            .interactiveDismissDisabled()
        }
        .alert("Would you like to set the app's theme to this color?", isPresented: $asksTheme) {
            Button("Keep Current", role: .cancel) { go(to: .summary) }
            Button("Set as Default") {
                model.themeColor = draft.color
                go(to: .summary)
            }
        } message: {
            Text("You can always change the app's theme under Customization in Settings.")
        }
        .onAppear {
            draft.color = model.themeColor
            draft.startMinute = defaultTaskStart
        }
    }

    private var questions: some View {
        ZStack {
            background
                .ignoresSafeArea()
                .animation(Motion.screen, value: step)
            VStack(spacing: Theme.Spacing.md) {
                OnboardingTopBar(progress: progress, showsBack: step.showsBack, showsSkip: step.showsSkip,
                                 onBack: back, onSkip: skip)
                    .padding(.horizontal, Theme.Spacing.xs)
                ZStack {
                    content
                        .id(step)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.horizontal, Theme.Spacing.gutter)
                footer
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.sm)
            }
        }
    }

    // MARK: Layout

    @ViewBuilder
    private var background: some View {
        switch step {
        case .wake: DayBackdrop(isNight: false)
        case .bed: DayBackdrop(isNight: true)
        case .color: ColorScribbles(color: draft.color)
        default: Theme.background
        }
    }

    private var stepTint: Color {
        switch step {
        case .wake: TaskColor.coral.color
        case .bed: Theme.nightButton
        case .time, .duration, .color: draft.color.color
        default: model.tint
        }
    }

    private var progress: Double {
        let first = OnboardingStep.start.rawValue
        let count = OnboardingStep.allCases.count - first
        return Double(step.rawValue - first + 1) / Double(count)
    }

    private var dayWord: String { tomorrow ? "tomorrow" : "today" }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .welcome, .timeline, .helps:
            EmptyView()
        case .start:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                StepHeading(before: "Let's get started by planning ", highlight: dayWord, after: "…",
                            subtitle: "This will only take a few steps.")
                Spacer(minLength: 0)
                Image(decorative: "lumi-plan")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 320)
                    .breathing()
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
            }
        case .wake:
            VStack(spacing: Theme.Spacing.lg) {
                StepHeading(before: tomorrow ? "When will you " : "When did you ", highlight: "wake up", after: "?",
                            subtitle: "\(AppConfig.name) will help you start your day right.")
                Spacer(minLength: 0)
                TimeWheel(minute: $wake, range: (3 * 60)...(13 * 60), color: TaskColor.coral.color,
                          symbol: "alarm.fill", idle: Theme.secondary, showsArrows: true, width: 200)
                Spacer(minLength: 0)
            }
        case .bed:
            VStack(spacing: Theme.Spacing.lg) {
                StepHeading(before: "When will you ", highlight: "go to bed", after: "?",
                            subtitle: "Setting a steady bedtime helps your body keep its own clock.")
                Spacer(minLength: 0)
                TimeWheel(minute: $bed, range: max(wake + 60, 18 * 60)...(26 * 60 + 45),
                          color: Theme.surface, symbol: "moon.fill", idle: Theme.onAccent.opacity(0.75),
                          selectedText: Theme.nightTop, showsArrows: true, width: 200)
                Spacer(minLength: 0)
            }
        case .task:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                StepHeading(before: "What's up ", highlight: "next", after: "?",
                            subtitle: "Enter something you want to get done \(dayWord).")
                Spacer(minLength: 0)
                TaskEntryCard(draft: $draft) { if draft.canSave { next() } }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Here are some suggestions:")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    ScrollView(.horizontal) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            ForEach(0..<2, id: \.self) { row in
                                HStack(spacing: Theme.Spacing.sm) {
                                    ForEach(Array(TaskSuggestion.common.enumerated()).filter { $0.offset % 2 == row },
                                            id: \.element.id) { _, suggestion in
                                        SuggestionTile(suggestion: suggestion,
                                                       isSelected: draft.trimmedTitle == suggestion.title) {
                                            draft.title = suggestion.title
                                            draft.symbol = suggestion.symbol
                                            draft.symbolPicked = true
                                            draft.duration = suggestion.duration
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.vertical, 2)
                    }
                    .scrollIndicators(.hidden)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, -Theme.Spacing.gutter)
                }
                .dynamicTypeSize(...Theme.denseTypeLimit)
                Spacer(minLength: 0).frame(maxHeight: Theme.Spacing.section)
            }
            .onChange(of: draft.title) { _, title in
                // Typing over a suggestion goes back to guessing the icon from the words.
                if !TaskSuggestion.common.contains(where: { $0.title == title }) {
                    draft.symbolPicked = false
                    draft.symbol = TaskSymbols.guess(for: title)
                }
            }
        case .time:
            VStack(spacing: Theme.Spacing.lg) {
                StepHeading(before: "At what ", highlight: "time", after: "?", subtitle: "Choose a start time for your task.")
                TaskPreviewCard(draft: draft)
                Spacer(minLength: 0)
                TimeWheel(minute: $draft.startMinute, range: wake...max(wake, bed - 15),
                          color: draft.color.color, symbol: nil, idle: Theme.secondary, showsArrows: true, width: 200)
                Spacer(minLength: 0)
            }
        case .duration:
            VStack(spacing: Theme.Spacing.lg) {
                StepHeading(before: "How ", highlight: "long", after: "?", subtitle: "Set a duration for your task.")
                TaskPreviewCard(draft: draft)
                Spacer(minLength: 0)
                DurationChips(duration: $draft.duration, color: draft.color.color)
                Button { showsDuration = true } label: {
                    Text("Need a different duration?")
                        .font(Theme.Typeface.subheadline.weight(.medium))
                        .foregroundStyle(.tint)
                        .frame(minHeight: Theme.Size.target)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                Spacer(minLength: 0)
                Spacer(minLength: 0)
            }
        case .color:
            VStack(spacing: Theme.Spacing.lg) {
                StepHeading(before: "What ", highlight: "color", after: "?", subtitle: "Pick a color for your task.")
                TaskPreviewCard(draft: draft)
                Spacer(minLength: 0)
                ColorDots(selection: $draft.color)
                Spacer(minLength: 0)
                Spacer(minLength: 0)
            }
        case .summary:
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    StepHeading(before: "", highlight: "Awesome!", after: " That's a great plan.",
                                subtitle: "You're all set! It's time to make \(dayWord) count.")
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Your \(AppConfig.name) plan:")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        VStack(alignment: .leading, spacing: 0) {
                            PlanSummaryRow(symbol: "alarm.fill", color: .coral, title: "Rise and Shine",
                                           time: TimeText.clock(wake), isDone: wakePassed)
                            if draft.canSave {
                                PlanSummaryRow(symbol: draft.symbol, color: draft.color, title: draft.trimmedTitle,
                                               time: TimeText.range(start: draft.startMinute, duration: draft.duration),
                                               height: min(CGFloat(draft.duration) * 0.9, 90))
                            }
                            PlanSummaryRow(symbol: "moon.fill", color: .indigo, title: "Wind Down",
                                           time: TimeText.clock(bed), showsConnector: false)
                        }
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                        .shadow(color: .black.opacity(0.07), radius: 14, y: 6)
                    }
                }
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollIndicators(.hidden)
        }
    }

    /// Planning today after the wake-up time: "Rise and Shine" is already behind you.
    private var wakePassed: Bool {
        !tomorrow && wake <= PlanDay.minuteOfDay(.now)
    }

    @ViewBuilder
    private var footer: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            switch step {
            case .start:
                Button {
                    withAnimation(Motion.quick) { tomorrow.toggle() }
                } label: {
                    Text(tomorrow ? "Plan for today instead" : "Plan for tomorrow instead")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                PrimaryButton(title: "Start Planning") { go(to: .wake) }
            case .task:
                PrimaryButton(title: "Continue") { next() }
                    .disabled(!draft.canSave)
            case .color:
                PrimaryButton(title: "Continue") {
                    if draft.color != model.themeColor { asksTheme = true } else { go(to: .summary) }
                }
            case .summary:
                PrimaryButton(title: "Finish Setup") { showsNotifications = true }
            default:
                PrimaryButton(title: "Continue") { next() }
            }
        }
    }

    // MARK: Flow

    private var defaultTaskStart: Int {
        let now = tomorrow ? wake + 60 : max(PlanDay.nextQuarter, wake + 60)
        return min(now, max(wake, bed - 60))
    }

    private func next() {
        guard let following = OnboardingStep(rawValue: step.rawValue + 1) else { return }
        if following == .time { draft.startMinute = defaultTaskStart }
        go(to: following)
    }

    private func go(to target: OnboardingStep) {
        if step == .bed || step == .wake { draft.startMinute = defaultTaskStart }
        withAnimation(Motion.step) { step = target }
    }

    private func back() {
        guard let previous = OnboardingStep(rawValue: step.rawValue - 1) else { return }
        go(to: previous)
    }

    /// The defaults the brief names: wake 7:00, bed 23:00, no first task.
    private func skip() {
        wake = 7 * 60
        bed = 23 * 60
        draft.title = ""
        go(to: .summary)
    }

    private func finish() {
        let day = tomorrow ? PlanDay.adding(1, to: PlanDay.today) : PlanDay.today
        model.wakeMinute = wake
        model.bedMinute = bed
        FirstPlan.create(in: context, day: day, wake: wake, bed: bed,
                            first: draft.canSave ? draft : nil, alerts: model.defaultAlerts)
        TaskActions.save(context)
        model.selectedDay = day
        model.onboardingDone = true
    }
}
