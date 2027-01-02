import SwiftData
import SwiftUI

/// The first start: a seed is planted, and every answer lets it grow until the flower of this cycle stands on the sill.
struct OnboardingView: View {
    let screen: Screen
    let diary: Diary
    @Environment(AppModel.self) private var model
    @Environment(FlowerStage.self) private var stage
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var step = FirstStep.welcome
    @State private var isForward = true
    @State private var days: Set<Day> = []
    @State private var birthYear = 2000
    @State private var access = NotificationAccess.notAsked
    @State private var wordsEnd: CGFloat = 0

    private var steps: [FirstStep] { FirstStep.steps(goal: model.goal, finishedCycles: diary.book.finished.count) }

    private var height: CGFloat {
        switch step {
        case .welcome: screen.size.height * (textSize.isAccessibilitySize ? 0.34 : screen.size.height < 720 ? 0.50 : 0.58)
        case .flower: SillLayout.height(wanted: screen.size.height - screen.foot + Theme.Size.tabBar - 4, top: top, width: screen.size.width)
        // The calendar needs more room than the other questions.
        case .dates: screen.size.height * (textSize.isAccessibilitySize ? 0.26 : 0.29)
        default: screen.size.height * (textSize.isAccessibilitySize ? 0.27 : 0.33)
        }
    }
    private var top: CGFloat { step == .flower ? max(screen.safeTop + 96, wordsEnd + 10) : screen.safeTop + 4 }

    var body: some View {
        ZStack(alignment: .top) {
            Theme.page
            VStack(spacing: 0) {
                GrowingSill(width: screen.size.width, height: height, top: top, pose: step == .welcome ? .welcome : nil)
                    .frame(height: height, alignment: .top)
                ZStack(alignment: .top) { lower.id(step).transition(turn) }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .clipped()
                foot
            }
            if step == .flower {
                FlowerWords(diary: diary)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, screen.safeTop + 6)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { wordsEnd = $0 }
                    .transition(.offset(y: -60).combined(with: .opacity))
            }
            if step != .welcome, step != .flower {
                RoundButton(symbol: "chevron.left", name: "Back", action: back)
                    .padding(.leading, Theme.Spacing.gutter - 2)
                    .padding(.top, screen.safeTop)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.offset(x: -70))
            }
        }
        .frame(width: screen.size.width, height: screen.size.height)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .sensoryFeedback(.impact(weight: .light), trigger: step)
        .onAppear { stage.sow(rose(0)) }
        .onChange(of: days) { stage.show(rose(latest), open: Double(latest)) }
    }

    private var turn: AnyTransition {
        guard !reduceMotion else { return .opacity }
        return .asymmetric(insertion: .move(edge: isForward ? .trailing : .leading), removal: .move(edge: isForward ? .leading : .trailing))
    }

    // MARK: Pages

    @ViewBuilder private var lower: some View {
        switch step {
        case .welcome:
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Every cycle is a flower").font(Theme.Typeface.display).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                    Text("One petal for each day. See when your period is likely, write how you are, and keep every cycle.").font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                    Text("It all stays on this phone. There is no account.").font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
            }
            .scrollBounceBehavior(.basedOnSize)
        case .goal:
            QuestionPage(title: "What shall your flower show?", note: "You can change it later.") {
                ForEach(Goal.allCases) { goal in ChoiceRow(title: goal.title, note: goal.note, isOn: model.goal == goal) { model.goal = goal } }
            }
        case .dates:
            QuestionPage(title: model.goal == .pregnancy ? "When did your last period start?" : "When was your last period?",
                         note: model.goal == .pregnancy ? "The weeks are counted from its first day." : "Tap its first day, then correct the length. Older ones make the dates better.") {
                PeriodMonths(days: $days, today: diary.today, length: model.periodLength, count: 12)
            }
        case .length:
            @Bindable var model = model
            QuestionPage(title: "How long is your usual cycle?", note: "From the first day of one period to the day before the next. If you don't know, leave it as it is.") {
                NumberWheel(name: "Cycle", values: Array(CycleBook.shortest...CycleBook.longest), text: \.days, value: $model.cycleLength)
            }
        case .regular:
            QuestionPage(title: "Is it about the same each time?", note: "If not, the likely dates get more room.") {
                answer("Yes, within a few days", AnswerKey.regular, "yes")
                answer("No, it changes a lot", AnswerKey.regular, "no")
                answer("I don't know yet", AnswerKey.regular, "unknown")
            }
        case .hormones:
            QuestionPage(title: "Do you take the pill or other hormones?", note: "Then there are no fertile days to guess, and the flower shows none.") {
                answer("Yes", AnswerKey.birthControl, "yes")
                answer("No", AnswerKey.birthControl, "no")
            }
        case .before:
            QuestionPage(title: "What often comes before your period?", note: "These stand first when you write a day. Leave it empty if nothing does.") {
                Card { UsualSymptoms() }
            }
        case .birth:
            QuestionPage(title: "In which year were you born?", note: "In the first years other lengths are usual. Under 16 there is nothing about sex in the app.") {
                NumberWheel(name: "Year of birth", values: Array((diary.today.parts.year - 80...diary.today.parts.year - 8).reversed()), text: { String($0) }, value: $birthYear)
                QuietButton(title: "I don't want to say") { model.birthYear = nil; move(1) }.frame(maxWidth: .infinity)
            }
        case .reminders:
            QuestionPage(title: "Shall the app remind you?", note: "They are off until you turn them on.") {
                RowCard { ReminderSwitches(access: $access) }
                QuietCard()
            }
        case .flower: Color.clear
        }
    }

    private func answer(_ title: String, _ key: String, _ value: String) -> some View {
        ChoiceRow(title: title, isOn: model.answer(key) == value) { model.setAnswer(value, for: key) }
    }

    private var foot: some View {
        VStack(spacing: 0) {
            MainButton(title: buttonTitle, action: next)
                .disabled(!canGoOn)
                .opacity(canGoOn ? 1 : 0.45)
                .animation(Motion.quick, value: canGoOn)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, max(Theme.Spacing.md, screen.safeBottom))
        .background(Theme.page)
        .background(alignment: .top) {
            // The page runs out softly above the button.
            LinearGradient(colors: [Theme.page.opacity(0), Theme.page], startPoint: .top, endPoint: .bottom).frame(height: 24).offset(y: -24).allowsHitTesting(false)
        }
    }

    private var buttonTitle: String {
        switch step {
        case .welcome: "Plant the seed"
        case .dates: days.isEmpty ? "I don't remember" : "Continue"
        case .flower: "Keep my flower"
        default: "Continue"
        }
    }

    private var canGoOn: Bool {
        switch step {
        case .dates: model.goal != .pregnancy || !days.isEmpty
        case .regular: model.answer(AnswerKey.regular) != nil
        case .hormones: model.answer(AnswerKey.birthControl) != nil
        default: true
        }
    }

    // MARK: Turning pages

    private func next() {
        guard canGoOn else { return }
        store()
        if step == .flower { finish() } else { move(1) }
    }

    private func back() { move(-1) }

    private func move(_ way: Int) {
        // The steps can change with the answer that was just given, so it goes by order, not by place.
        let all = FirstStep.steps(goal: model.goal, finishedCycles: step == .dates ? cycles(in: days) : diary.book.finished.count)
        let new = way > 0 ? all.first { $0.rawValue > step.rawValue } : all.last { $0.rawValue < step.rawValue }
        guard let new else { return }
        isForward = way > 0
        withAnimation(reduceMotion ? nil : Motion.grow) { step = new }
        stage.grow(to: new.growth, head: new.bud)
        if new == .flower { Task { await bloom() } } else if step != .flower { stage.show(rose(latest), open: Double(latest)) }
    }

    /// What is on the page counts as the answer, also when nothing was moved.
    private func store() {
        switch step {
        case .dates: PeriodKeeper.follow(days, diary, model: model, in: context)
        case .birth: model.birthYear = birthYear
        case .before: if model.answer(AnswerKey.pms) == nil { model.setAnswer("none", for: AnswerKey.pms) }
        default: break
        }
        if model.isChild(diary.today), model.goal == .conceive { model.goal = .trackPeriod }
    }

    private func finish() {
        model.seenDay = diary.today
        withAnimation(Motion.slide) { model.onboardingDone = true }
    }

    /// The bud opens, petal by petal, up to today.
    private func bloom() async {
        try? await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 900))
        stage.unfold(diary.petals(), from: min(diary.open, Double(latest)), to: diary.open)
    }

    // MARK: The bud while the dates are marked

    /// Days of the newest period that is marked.
    private var latest: Int { book(days).current?.periodLength ?? 0 }
    private func cycles(in days: Set<Day>) -> Int { book(days).finished.count }
    private func book(_ days: Set<Day>) -> CycleBook { CycleBook(model.cycleInput(periodDays: Array(days), today: diary.today)) }

    private func rose(_ count: Int) -> [Petal] { (0..<24).map { Petal(kind: $0 < count ? .rose : .plain) } }
}
