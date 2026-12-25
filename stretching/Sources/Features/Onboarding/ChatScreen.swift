import SwiftUI

/// Steps 2 to 13: Noa asks, you tap an answer, and the whole conversation stays on screen with
/// your answers outlined. Every answer is saved as it is given, so Back and a relaunch both pick up
/// where you were.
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
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(pastSteps, id: \.self) { past in
                            messages(past.question)
                            answers(for: past, live: false)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("You answered: \(answerText(past))")
                            messages(past.reply)
                        }
                        if revealed {
                            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                messages(step.question)
                                answers(for: step, live: true)
                            }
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
                .onChange(of: revealed) { _, _ in scrollToEnd(proxy) }
                .onChange(of: step) { _, _ in scrollToEnd(proxy) }
                .defaultScrollAnchor(.bottom, for: .initialOffset)
                .defaultScrollAnchor(.bottom, for: .sizeChanges)
            }
        }
        .animation(Motion.step, value: revealed)
        .sensoryFeedback(.selection, trigger: picked) { _, new in new != nil }
        .sensoryFeedback(.selection, trigger: draftPreferences)
        .task(id: step) { await reveal() }
    }

    // MARK: Pieces

    private let bottomID = "chat-bottom"

    /// Back and a hairline of progress. The chat itself shows how far along you are.
    private var header: some View {
        HStack(spacing: Theme.Spacing.xs) {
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
            ProgressBar(value: Double(step.number) / Double(ChatStep.allCases.count), height: 4)
                .accessibilityLabel("Step \(step.number) of \(ChatStep.allCases.count)")
                .padding(.trailing, Theme.Spacing.gutter)
        }
        .padding(.leading, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.xxs)
    }

    @ViewBuilder
    private func messages(_ lines: [CoachMessage]) -> some View {
        ForEach(Array(lines.enumerated()), id: \.offset) { _, message in
            switch message {
            case .text(let text): ChatBubble(text: text)
            case .fact(let title, let text): ChatBubble(text: text, title: title)
            case .art(let art): ChatArt(art: art)
            }
        }
    }

    /// The answers to one step. The current step's can be tapped; a past step keeps all of its
    /// answers on screen with yours outlined, so the chat reads as a record of what you chose.
    @ViewBuilder
    private func answers(for step: ChatStep, live: Bool) -> some View {
        VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
            switch step {
            case .intro:
                options([("go", "Let's go")], selected: live ? picked : "go", live: live) { _ in advance() }
            case .goal:
                choices(MainGoal.self, current: model.goal, live: live) { model.goal = $0 }
            case .startFocus:
                choices(StartFocus.self, current: model.startFocus, live: live) { model.startFocus = $0 }
            case .familiarity:
                choices(Familiarity.self, current: model.familiarity, live: live) { model.familiarity = $0 }
            case .flexibility:
                choices(Flexibility.self, current: model.flexibility, live: live) { model.flexibility = $0 }
            case .routine:
                choices(DailyRoutine.self, current: model.routine, live: live) { model.routine = $0 }
            case .exercise:
                choices(ExerciseFrequency.self, current: model.exercise, live: live) { model.exercise = $0 }
            case .birthDate:
                hint("Choose")
                if live {
                    DatePicker("Birth date", selection: $draftDate, in: birthRange, displayedComponents: .date)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)
                    CompactButton(title: "Continue") { confirmDraft() }
                } else {
                    OptionBox(title: answerText(step), isSelected: true, isLocked: true) {}
                }
            case .preferences:
                hint("Select all that apply")
                // Two columns: ten answers in one column are taller than the screen and push the
                // question out of view.
                LazyVGrid(columns: preferenceColumns, spacing: Theme.Spacing.xs) {
                    ForEach(FitnessPreference.allCases) { option in
                        let isOn = live ? draftPreferences.contains(option) : model.preferences.contains(option)
                        OptionBox(title: option.title, isSelected: isOn, isMulti: true, fillsWidth: true,
                                  isLocked: !live) {
                            if draftPreferences.contains(option) {
                                draftPreferences.remove(option)
                            } else {
                                draftPreferences.insert(option)
                            }
                        }
                    }
                }
                if live {
                    CompactButton(title: "Continue", isEnabled: !draftPreferences.isEmpty) { confirmDraft() }
                        .padding(.top, Theme.Spacing.xs)
                }
            case .sleep:
                choices(SleepHours.self, current: model.sleep, live: live) { model.sleep = $0 }
            case .water:
                choices(WaterIntake.self, current: model.water, live: live) { model.water = $0 }
            case .sex:
                choices(Sex.self, current: model.sex, live: live) { model.sex = $0 }
            case .welcome, .building, .trial:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.sm)
    }

    private var preferenceColumns: [GridItem] {
        [GridItem(.flexible(), spacing: Theme.Spacing.xs), GridItem(.flexible())]
    }

    private func hint(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .padding(.bottom, Theme.Spacing.xxs)
    }

    private func choices<Choice: ChatChoice>(_ type: Choice.Type, current: Choice?, live: Bool,
                                             set: @escaping (Choice) -> Void) -> some View {
        let options = Choice.allCases.map { ($0.rawValue, $0.title) }
        let selected = live ? (picked ?? current?.rawValue) : current?.rawValue
        return self.options(options, selected: selected, live: live) { raw in
            guard let choice = Choice(rawValue: raw) else { return }
            set(choice)
            advance()
        }
    }

    @ViewBuilder
    private func options(_ options: [(String, String)], selected: String?, live: Bool,
                         onPick: @escaping (String) -> Void) -> some View {
        if options.count > 1 { hint("Select one") }
        ForEach(options, id: \.0) { option in
            OptionBox(title: option.1, isSelected: selected == option.0, isLocked: !live) {
                guard picked == nil else { return }
                picked = option.0
                onPick(option.0)
            }
        }
    }

    // MARK: Behaviour

    /// Noa "types" for a moment, then the question and its answers appear.
    private func reveal() async {
        revealed = false
        picked = nil
        if step == .birthDate, let birthDate = model.birthDate { draftDate = birthDate }
        if step == .preferences { draftPreferences = model.preferences }
        try? await Task.sleep(for: typingPause)
        guard !Task.isCancelled else { return }
        revealed = true
    }

    /// Noa's reply to the last answer stays alone on screen for this long. A fact gets time to be
    /// read before the next question and its answers push it up.
    private var typingPause: Duration {
        let followsFact = step.previous?.reply.contains { message in
            if case .fact = message { return true }
            return false
        } ?? false
        if followsFact { return Motion.typingAfterFact }
        return reduceMotion ? Motion.typingReduced : Motion.typing
    }

    /// Leaves the chosen answer outlined long enough to see, then moves on.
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

    /// Follows the newest message: the typing dots, then the question and every one of its answers.
    private func scrollToEnd(_ proxy: ScrollViewProxy) {
        Task {
            try? await Task.sleep(for: .milliseconds(120))
            withAnimation(Motion.animation(Motion.step, reduceMotion: reduceMotion)) {
                proxy.scrollTo(bottomID, anchor: .bottom)
            }
        }
    }

    /// Your answer to a past step, in words, for VoiceOver and the birth date box.
    private func answerText(_ past: ChatStep) -> String {
        switch past {
        case .intro: "Let's go"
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
