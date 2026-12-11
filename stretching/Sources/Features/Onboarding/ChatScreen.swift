import SwiftUI

/// Steps 2 to 13: Noa asks, you answer with a pill, and the conversation stays on screen. Every
/// answer is saved as it is given, so Back and a relaunch both pick up where you were.
struct ChatScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The current question has been "typed" and its answers are showing.
    @State private var revealed = false
    /// A single-choice answer just tapped, shown filled for a moment before the chat moves on.
    @State private var picked: String?
    @State private var draftDate = Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now
    @State private var draftPreferences: Set<FitnessPreference> = []

    private var step: ChatStep { model.chatStep }

    private var pastSteps: [ChatStep] {
        ChatStep.allCases.filter { $0.isChat && $0 < step }
    }

    private var birthRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let oldest = calendar.date(from: DateComponents(year: 1920, month: 1, day: 1)) ?? .distantPast
        let youngest = calendar.date(byAdding: .year, value: -13, to: .now) ?? .now
        return oldest...youngest
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        ForEach(pastSteps, id: \.self) { past in
                            coachLines(past.question)
                            ChatBubble(text: answerText(past), fromCoach: false)
                                .padding(.vertical, Theme.Spacing.xxs)
                            coachLines(past.reply)
                        }
                        if revealed {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                                coachLines(step.question)
                                answers
                                    .padding(.top, Theme.Spacing.xs)
                            }
                            .id(questionID)
                            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                        } else {
                            TypingDots()
                                .transition(.opacity)
                        }
                        Color.clear.frame(height: 1).id(bottomID)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.md)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: revealed) { _, _ in scrollToEnd(proxy) }
                .onChange(of: step) { _, _ in scrollToEnd(proxy) }
                .defaultScrollAnchor(.bottom, for: .initialOffset)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if revealed && (step == .birthDate || step == .preferences) {
                PrimaryButton(title: "Continue", isEnabled: step != .preferences || !draftPreferences.isEmpty) {
                    confirmDraft()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.background)
                .transition(.opacity)
            }
        }
        .animation(Motion.step, value: revealed)
        .sensoryFeedback(.selection, trigger: picked) { _, new in new != nil }
        .sensoryFeedback(.selection, trigger: draftPreferences)
        .task(id: step) { await reveal() }
    }

    // MARK: Pieces

    private let bottomID = "chat-bottom"
    private let questionID = "chat-question"

    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button {
                if let previous = step.previous { model.chatStep = previous }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")
            ProgressBar(value: Double(step.number) / Double(ChatStep.allCases.count))
                .accessibilityLabel("Step \(step.number) of \(ChatStep.allCases.count)")
            Text("\(step.number)/\(ChatStep.allCases.count)")
                .font(Theme.Typeface.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.secondary)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.top, Theme.Spacing.xxs)
    }

    @ViewBuilder
    private func coachLines(_ lines: [String]) -> some View {
        ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
            ChatBubble(text: line, showsAvatar: index == lines.count - 1)
        }
    }

    @ViewBuilder
    private var answers: some View {
        switch step {
        case .intro:
            pills([("go", "Sounds good")], selected: picked) { _ in advance() }
        case .goal:
            choices(MainGoal.self, selected: model.goal) { model.goal = $0 }
        case .startFocus:
            choices(StartFocus.self, selected: model.startFocus) { model.startFocus = $0 }
        case .familiarity:
            choices(Familiarity.self, selected: model.familiarity) { model.familiarity = $0 }
        case .flexibility:
            choices(Flexibility.self, selected: model.flexibility) { model.flexibility = $0 }
        case .routine:
            choices(DailyRoutine.self, selected: model.routine) { model.routine = $0 }
        case .exercise:
            choices(ExerciseFrequency.self, selected: model.exercise) { model.exercise = $0 }
        case .birthDate:
            DatePicker("Birth date", selection: $draftDate, in: birthRange, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        case .preferences:
            VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
                selectLabel(multi: true)
                FlowLayout(alignment: .trailing) {
                    ForEach(FitnessPreference.allCases) { option in
                        ChoicePill(title: option.title, isSelected: draftPreferences.contains(option), isMulti: true) {
                            if draftPreferences.contains(option) {
                                draftPreferences.remove(option)
                            } else {
                                draftPreferences.insert(option)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        case .sleep:
            choices(SleepHours.self, selected: model.sleep) { model.sleep = $0 }
        case .water:
            choices(WaterIntake.self, selected: model.water) { model.water = $0 }
        case .sex:
            choices(Sex.self, selected: model.sex) { model.sex = $0 }
        case .welcome, .building, .trial:
            EmptyView()
        }
    }

    private func selectLabel(multi: Bool) -> some View {
        Text(multi ? "Select all that apply" : "Select one")
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
    }

    private func choices<Choice: ChatChoice>(_ type: Choice.Type, selected: Choice?,
                                             set: @escaping (Choice) -> Void) -> some View {
        let options = Choice.allCases.map { ($0.rawValue, $0.title) }
        return pills(options, selected: picked ?? selected?.rawValue) { raw in
            guard let choice = Choice(rawValue: raw) else { return }
            set(choice)
            advance()
        }
    }

    private func pills(_ options: [(String, String)], selected: String?, onPick: @escaping (String) -> Void) -> some View {
        VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
            selectLabel(multi: false)
            ForEach(options, id: \.0) { option in
                ChoicePill(title: option.1, isSelected: selected == option.0) {
                    guard picked == nil else { return }
                    picked = option.0
                    onPick(option.0)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    // MARK: Behaviour

    /// Noa "types" for a moment, then the question and its answers appear.
    private func reveal() async {
        revealed = false
        picked = nil
        if step == .birthDate, let birthDate = model.birthDate { draftDate = birthDate }
        if step == .preferences { draftPreferences = model.preferences }
        try? await Task.sleep(for: reduceMotion ? Motion.typingReduced : Motion.typing)
        guard !Task.isCancelled else { return }
        revealed = true
    }

    /// Leaves the chosen pill filled long enough to see, then moves on.
    private func advance() {
        Task {
            try? await Task.sleep(for: .milliseconds(260))
            if let next = step.next { model.chatStep = next }
        }
    }

    private func confirmDraft() {
        switch step {
        case .birthDate: model.birthDate = draftDate
        case .preferences: model.preferences = draftPreferences
        default: break
        }
        if let next = step.next { model.chatStep = next }
    }

    /// Once the new question is laid out, brings it to the top so its answers fit below it; while
    /// Noa is typing, follows the typing dots at the bottom.
    private func scrollToEnd(_ proxy: ScrollViewProxy) {
        let target = revealed ? questionID : bottomID
        let anchor: UnitPoint = revealed ? .top : .bottom
        Task {
            try? await Task.sleep(for: .milliseconds(60))
            withAnimation(Motion.animation(Motion.step, reduceMotion: reduceMotion)) {
                proxy.scrollTo(target, anchor: anchor)
            }
        }
    }

    /// Your answer to a past step, as your chat bubble shows it.
    private func answerText(_ past: ChatStep) -> String {
        switch past {
        case .intro: "Sounds good"
        case .goal: model.goal?.title ?? "Skipped"
        case .startFocus: model.startFocus?.title ?? "Skipped"
        case .familiarity: model.familiarity?.title ?? "Skipped"
        case .flexibility: model.flexibility?.title ?? "Skipped"
        case .routine: model.routine?.title ?? "Skipped"
        case .exercise: model.exercise?.title ?? "Skipped"
        case .birthDate: model.birthDate?.formatted(date: .long, time: .omitted) ?? "Skipped"
        case .preferences:
            model.preferences.isEmpty ? "Skipped"
                : FitnessPreference.allCases.filter(model.preferences.contains).map(\.title).joined(separator: ", ")
        case .sleep: model.sleep?.title ?? "Skipped"
        case .water: model.water?.title ?? "Skipped"
        case .sex: model.sex?.title ?? "Skipped"
        case .welcome, .building, .trial: ""
        }
    }
}
