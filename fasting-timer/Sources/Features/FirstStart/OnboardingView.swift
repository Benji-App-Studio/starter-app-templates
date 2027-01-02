import SwiftData
import SwiftUI

/// The first start: a candle is made. Every answer dips it once more in the wax; then it is cut to length.
struct OnboardingView: View {
    let layout: TableLayout
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(Candle.self) private var candle
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = FirstStep.welcome
    @State private var isForward = true
    @State private var plan = FastingProtocol.with(id: FastingProtocol.defaultID)
    @State private var access = NotificationAccess.notAsked

    private var steps: [FirstStep] { FirstStep.steps(asksBody: model.profile.keepsMeals || model.profile.keepsWeight) }

    var body: some View {
        ZStack(alignment: .top) {
            WelcomePage(isOn: step == .welcome, layout: layout, onStart: next)
            FirstCandlePage(isOn: step == .candle, layout: layout, plan: $plan, onBack: back, onDone: next)
            if !step.showsTable {
                // All the answers about health must be in view before "None of these" can be tapped.
                TablePanel(layout: layout, needs: step == .care ? 530 : 0) {
                    ZStack {
                        question
                            .id(step)
                            .transition(turn)
                    }
                    .clipped()
                } foot: {
                    MainButton(title: step == .care && !hasCare ? "None of these" : "Continue", action: next)
                        .disabled(!canGoOn)
                        .opacity(canGoOn ? 1 : 0.45)
                        .animation(Motion.quick, value: canGoOn)
                }
                .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sensoryFeedback(.impact(weight: .light), trigger: step)
        .onAppear { candle.welcome() }
    }

    @ViewBuilder private var question: some View {
        switch step {
        case .lastBite:
            QuestionPage(title: "When is your last bite, most evenings?", note: "That is when your candle is lit.", onBack: back) {
                TimeCard(name: "Last bite", key: Profile.Key.eatEnd, usual: 20 * 60)
            }
        case .firstBite:
            QuestionPage(title: "And your first bite the next day?", note: "A coffee with milk counts too.", onBack: back) {
                TimeCard(name: "First bite", key: Profile.Key.eatStart, usual: 8 * 60)
                GapCard(hours: gap)
            }
        case .experience:
            QuestionPage(title: "Have you fasted before?", note: "It sets how long your first candle is.", onBack: back) {
                ForEach(Self.experiences, id: \.id) { option in
                    ChoiceRow(title: option.title, note: option.note, isOn: model.answers[Profile.Key.experience] == option.id) {
                        model.setAnswer(option.id, for: Profile.Key.experience)
                    }
                }
            }
        case .care:
            QuestionPage(title: "Is one of these true for you?", note: model.profile.needsCare ? "Your candle will be 12 hours at most, a normal night. Talk to your doctor before a longer one." : "Then a long fast can harm you, and your candle stays short.", onBack: back) {
                RowCard {
                    // With none of them the button says so.
                    CareQuestions(answers: Bindable(model).answers)
                }
            }
        case .keeps:
            QuestionPage(title: "What else do you want to write down?", note: "You can leave both off, and change it in Me.", onBack: back) {
                ChoiceRow(title: "What I eat", note: "Meals and their energy, in the Kitchen", isOn: model.profile.keepsMeals, isMany: true) {
                    Keeps.set("meals", !model.profile.keepsMeals, in: model)
                }
                ChoiceRow(title: "My weight", note: "A line over the weeks, in Me", isOn: model.profile.keepsWeight, isMany: true) {
                    Keeps.set("weight", !model.profile.keepsWeight, in: model)
                }
            }
        case .body:
            QuestionPage(title: "About your body", note: "For the energy of a day and your weight. It stays on this phone.", onBack: back) {
                BodyForm()
                QuietButton(title: "Not now", action: skipBody).frame(maxWidth: .infinity)
            }
        case .name:
            QuestionPage(title: "What is your name?", note: "You can leave it empty.", onBack: back) { NameField(onDone: next) }
        case .reminders:
            QuestionPage(title: "Shall Pip remind you?", note: "These two and nothing else. Both are off until you turn them on.", onBack: back) {
                RowCard { ReminderSwitches(access: $access) }
            }
        case .welcome, .candle: EmptyView()
        }
    }

    /// The ids are saved; only change the words.
    private static let experiences: [(id: String, title: String, note: String)] = [
        ("curious", "No, this is new", "One hour more than you do now"),
        ("notForMe", "I tried, and stopped", "A short one that you can keep up"),
        ("likes", "Yes, I fast already", "Sixteen hours to start with"),
    ]

    private var hasCare: Bool { CareQuestions.hasAnswer(model.answers) }

    private var canGoOn: Bool {
        switch step {
        case .experience: model.answers[Profile.Key.experience] != nil
        default: true
        }
    }

    /// Hours without food today, from the last bite to the first.
    private var gap: Double { Double((model.profile.eatStart - model.profile.eatEnd + 24 * 60) % (24 * 60)) / 60 }

    // MARK: Turning pages

    private func next() {
        guard canGoOn, let place = steps.firstIndex(of: step) else { return }
        store()
        guard place + 1 < steps.count else { return finish() }
        turn(to: steps[place + 1], forward: true)
    }

    private func back() {
        guard let place = steps.firstIndex(of: step), place > 0 else { return }
        turn(to: steps[place - 1], forward: false)
    }

    private func turn(to new: FirstStep, forward: Bool) {
        let old = step
        isForward = forward
        // Nothing is ticked before the person ticks it.
        if new == .keeps, model.answers[Profile.Key.keeps] == nil { model.setAnswer("", for: Profile.Key.keeps) }
        if new == .candle, forward { plan = .suggestion(gap: gap, experience: model.answers[Profile.Key.experience], limit: model.profile.longestHours) }
        withAnimation(Motion.slide) { step = new }
        switch new {
        case .welcome: candle.welcome()
        case .candle:
            if forward { candle.finishDipping(hours: plan.fastHours) } else { candle.cover(false) }
        case .reminders: candle.cover(true)
        default:
            if old.showsTable { candle.startDipping(at: new.depth) } else if forward { candle.dip(to: new.depth) } else { candle.undip(to: new.depth) }
        }
    }

    /// What is on the page counts as the answer, also when nothing was moved.
    private func store() {
        switch step {
        case .lastBite: if model.answers[Profile.Key.eatEnd] == nil { model.setAnswer("\(20 * 60)", for: Profile.Key.eatEnd) }
        case .firstBite: if model.answers[Profile.Key.eatStart] == nil { model.setAnswer("\(8 * 60)", for: Profile.Key.eatStart) }
        case .care:
            if !hasCare {
                model.setAnswer("none", for: Profile.Key.concerns)
                model.setAnswer("no", for: Profile.Key.pregnancy)
            }
        case .body: BodyForm.fill(model)
        default: break
        }
    }

    private func skipBody() {
        for key in [Profile.Key.height, Profile.Key.weight, Profile.Key.birthday, Profile.Key.target] { model.setAnswer(nil, for: key) }
        turn(to: .name, forward: true)
    }

    private func finish() {
        // The birthday can have changed what is allowed.
        preferences.protocolID = plan.fastHours <= model.profile.longestHours ? plan.id : FastingProtocol.nearest(to: 12, upTo: model.profile.longestHours).id
        let profile = model.profile
        if profile.keepsWeight, let weight = profile.startWeightKg, (try? context.fetchCount(FetchDescriptor<WeightEntry>())) == 0 {
            context.insert(WeightEntry(date: .now, kilograms: weight))
            try? context.save()
        }
        withAnimation(Motion.slide) {
            // Nobody who should ask a doctor first is asked to buy long candles.
            if profile.needsCare { model.paywallDismissed = true }
            model.onboardingDone = true
        }
    }

    private var turn: AnyTransition {
        guard !reduceMotion else { return .opacity }
        return .asymmetric(insertion: .move(edge: isForward ? .trailing : .leading), removal: .move(edge: isForward ? .leading : .trailing))
    }
}
