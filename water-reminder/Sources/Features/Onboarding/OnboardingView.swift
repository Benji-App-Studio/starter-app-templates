import SwiftData
import SwiftUI

/// The first start. One body of water carries it: it rises with each answer, runs out for the plan, takes the first
/// drink, and stays for the plans and for Today. Only the words and the cards change.
struct OnboardingView: View {
    let book: DayBook
    let layout: TodayLayout
    let desk: PourDesk
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(WaterBody.self) private var water
    @Environment(DayClock.self) private var clock
    @Environment(DrinkLog.self) private var log
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Beverage> { $0.free }, sort: \Beverage.order) private var freeDrinks: [Beverage]

    @AppStorage(OnboardingStep.key) private var step = OnboardingStep.welcome
    @State private var answers = GoalAnswers()
    /// The weight in the person's own unit, as it stands on the ruler.
    @State private var weight = GoalMath.defaultWeightKg
    @State private var hasDoctor: Bool?
    @State private var setsGoal = false
    @State private var words: CGFloat = 150
    @State private var shelf: CGFloat = 190
    @State private var isGoingOn = false
    @State private var isAsking = false

    private var goalMl: Int { settings.goalMl(answers: model.answers) }
    private var today: DayIntake { book.day(clock.today, today: clock.today) }
    private var place: TodayLayout {
        var result = layout
        result.words = words
        result.shelf = shelf
        return result
    }

    var body: some View {
        ZStack(alignment: .top) {
            Submerged(water: water) {
                ZStack(alignment: .topLeading) {
                    if step == .plan || step == .firstDrink {
                        JugScale(layout: place, goalMl: goalMl, unit: settings.unit, pace: nil, hour: "")
                            .transition(.opacity)
                    }
                    title
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, layout.safeTop + 52)
                        .id(step)
                        .transition(.asymmetric(insertion: .offset(y: 34).combined(with: .opacity), removal: .offset(y: -18).combined(with: .opacity)))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .ignoresSafeArea()
            }
            .allowsHitTesting(false)

            content
                .id(step)
                .transition(.asymmetric(insertion: .identity, removal: .offset(y: -18).combined(with: .opacity)))

            if step != .welcome {
                back
            }
        }
        .onAppear(perform: start)
        .onChange(of: step) { _, _ in arrive() }
        .onChange(of: place) { stand() }
        .onChange(of: today.hydrationMl) { stand() }
        .onChange(of: goalMl) { stand() }
        .haptic(.selection, trigger: step, enabled: settings.haptics)
        .haptic(.impact(weight: .light), trigger: desk.landings, enabled: settings.haptics)
    }

    // MARK: Words

    @ViewBuilder private var title: some View {
        switch step {
        case .plan:
            TodayWords(title: step.title, ml: goalMl, under: "a day, about \(max(1, goalMl / Volume.glassMl)) glasses",
                       unit: settings.unit, note: setsGoal ? "Your own number." : "This is how it adds up:")
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { words = $0 + 52 }
        case .firstDrink:
            TodayWords(title: step.title, ml: today.hydrationMl, under: "of \(Volume.amount(goalMl, in: settings.unit))",
                       unit: settings.unit, note: today.drinks.isEmpty ? "Tap a cup to pour it in." : "That is how every drink works: one tap.")
                .containerRelativeFrame(.horizontal, alignment: .leading) { width, _ in width * 0.64 - Theme.Spacing.gutter }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { words = $0 + 52 }
        case .reminders:
            heading(step.title, "\(settings.schedule.windowText.capitalizedFirst), when you had no drink for \(settings.schedule.intervalText). None after your glass is full.")
        default:
            heading(step.title, step.note)
        }
    }

    private func heading(_ title: String, _ note: String) -> some View {
        StepWords(title: title, note: note)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { words = $0 + 52 }
    }

    private var back: some View {
        Button { move(-1) } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 40, height: 40)
                .background(Theme.card, in: .circle)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.circle)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel("Back")
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, Theme.Spacing.md)
        .transition(.opacity)
    }

    // MARK: Cards and buttons

    private var content: some View {
        VStack(spacing: 0) {
            ScrollView {
                cards
                    .padding(.top, step == .plan || step == .reminders ? Theme.Spacing.xl + Theme.Spacing.xs : Theme.Spacing.lg)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.md)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .scrollEdgeEffectHidden(true, for: .all)
            .scrollDisabled(step == .firstDrink || step == .welcome)
            .padding(.top, words)
            foot
                .padding(.horizontal, step == .firstDrink ? Theme.Spacing.sm : Theme.Spacing.gutter)
                .padding(.bottom, layout.barLift)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    @ViewBuilder private var cards: some View {
        switch step {
        case .welcome, .firstDrink:
            EmptyView()
        case .units:
            ChoiceList(choices: [.init(value: VolumeUnit.ml, title: "Millilitres and kilograms"), .init(value: .oz, title: "Ounces and pounds")],
                       chosen: settings.unit) { unit in
                settings.unit = unit
                settings.weightUnit = unit == .ml ? .kg : .lbs
                readWeight()
                answered()
            }
        case .who:
            ChoiceList(choices: Sex.allCases.map { .init(value: $0, title: $0.title) }, chosen: answers.sex) { answers.sex = $0; answered() }
        case .weight:
            WeightRuler(value: $weight, range: GoalMath.weightRange(in: settings.weightUnit), unit: settings.weightUnit.rawValue)
                .rise(0)
                .haptic(.selection, trigger: weight, enabled: settings.haptics)
        case .movement:
            ChoiceList(choices: Activity.allCases.map { .init(value: $0, title: $0.title, symbol: $0.symbol) }, chosen: answers.activity) {
                answers.activity = $0; answered()
            }
        case .weather:
            ChoiceList(choices: Weather.allCases.map { .init(value: $0, title: $0.title, note: $0.note, symbol: $0.symbol) }, chosen: answers.weather) {
                answers.weather = $0; answered()
            }
        case .doctor:
            ChoiceList(choices: [.init(value: false, title: "No"), .init(value: true, title: "Yes", note: "You set that number in a moment.")],
                       chosen: hasDoctor) { yes in
                hasDoctor = yes
                setsGoal = yes
                settings.customGoalMl = yes ? Volume.glassMl * 6 : nil
                answered()
            }
        case .hours:
            hours.rise(0)
        case .plan:
            plan.rise(1)
        case .reminders:
            ReminderPreview(schedule: settings.schedule).rise(0)
        }
    }

    private var hours: some View {
        @Bindable var settings = settings
        return VStack(spacing: 0) {
            DatePicker("I wake up at", selection: $settings.startTime, displayedComponents: .hourAndMinute).frame(minHeight: 64)
            RowLine()
            DatePicker("I go to sleep at", selection: $settings.endTime, displayedComponents: .hourAndMinute).frame(minHeight: 64)
        }
        .font(Theme.Typeface.strong)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accent)
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private var plan: some View {
        Card(padding: Theme.Spacing.md, spacing: 0) {
            if setsGoal {
                GoalStepper(goalMl: goalMl, unit: settings.unit) { settings.customGoalMl = $0 }
            } else {
                GoalSum(answers: model.goalAnswers, unit: settings.unit, weightUnit: settings.weightUnit)
            }
        }
        .padding(.leading, 78)
        .animation(Motion.quick, value: setsGoal)
    }

    @ViewBuilder private var foot: some View {
        switch step {
        case .welcome:
            MainButton(title: "Start") { move(1) }.rise(2)
        case .weight:
            MainButton(title: "Next") { saveWeight(); answered() }.rise(1)
        case .hours:
            MainButton(title: "Next") { answered() }.rise(1)
        case .plan:
            VStack(spacing: 0) {
                MainButton(title: "Take this glass") { move(1) }
                QuietButton(title: setsGoal ? "Work it out for me" : "Set the number myself") {
                    setsGoal.toggle()
                    settings.customGoalMl = setsGoal ? goalMl : nil
                }
            }
            .rise(2)
        case .firstDrink:
            VStack(spacing: Theme.Spacing.sm) {
                CupShelf(beverages: freeDrinks, unit: settings.unit, onPour: pour, onAmount: pour, onMore: nil)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                        shelf = $0 + Theme.Size.button + Theme.Spacing.sm + layout.barLift
                    }
                Group {
                    if today.drinks.isEmpty {
                        QuietButton(title: "Not now") { move(1) }.frame(minHeight: Theme.Size.button)
                    } else {
                        MainButton(title: "Next") { move(1) }
                    }
                }
                .animation(Motion.quick, value: today.drinks.isEmpty)
            }
            .rise(1)
        case .reminders:
            VStack(spacing: 0) {
                MainButton(title: "Turn on reminders", isWorking: isAsking, action: turnOnReminders)
                QuietButton(title: "Not now") { finish() }
            }
            .rise(1)
        default:
            EmptyView()
        }
    }

    // MARK: Water

    private func stand() {
        switch step {
        case .welcome: water.stand(at: layout.height * 0.62)
        case .plan: water.stand(at: place.top(for: 0) + 14)
        case .firstDrink: water.stand(at: place.top(for: today.share))
        // The friend stays clear of the words above.
        case .reminders: water.stand(at: place.top(for: min(0.3, today.share)))
        default:
            let count = Double((OnboardingStep.questions.firstIndex(of: step) ?? 0) + 1)
            water.stand(at: layout.height * (0.9 - 0.5 * count / Double(OnboardingStep.questions.count)))
        }
    }

    private func arrive() {
        stand()
        switch step {
        case .welcome:
            water.friendPlace = 0.5
            water.friendHeight = min(250, layout.height * 0.29)
            if water.friend == nil { water.change(to: CritterCatalog.critter(CritterCatalog.starterID)) }
        case .firstDrink, .reminders:
            water.friendPlace = WaterBody.friendHome
            water.friendHeight = place.friendHeight
            if water.friend == nil { water.change(to: CritterCatalog.critter(CritterCatalog.starterID)) }
        default:
            if water.friend != nil { water.change(to: nil) }
        }
    }

    // MARK: Steps

    private func start() {
        answers = model.goalAnswers
        if model.answers.isEmpty, Locale.current.measurementSystem == .us {
            settings.unit = .oz
            settings.weightUnit = .lbs
        }
        readWeight()
        setsGoal = settings.customGoalMl != nil
        water.show(nil)
        water.hasBottle = false
        stand()
        Task {
            try? await Task.sleep(for: water.isMoving ? .milliseconds(450) : .zero)
            arrive()
        }
    }

    private func readWeight() {
        weight = settings.weightUnit == .kg ? answers.kilograms : answers.pounds
    }

    private func saveWeight() {
        answers.weightKg = settings.weightUnit == .kg ? weight : GoalMath.kg(fromLbs: weight)
    }

    /// The answer is kept, a little water falls in, and the next page comes.
    private func answered() {
        guard !isGoingOn else { return }
        isGoingOn = true
        model.goalAnswers = answers
        water.pour(BeverageCatalog.waterColor, share: 0.04)
        Task {
            try? await Task.sleep(for: water.isMoving ? .milliseconds(430) : .milliseconds(160))
            isGoingOn = false
            move(1)
        }
    }

    private func move(_ by: Int) {
        guard let next = OnboardingStep(rawValue: step.rawValue + by) else { return }
        withAnimation(Motion.arrive) { step = next }
    }

    private func pour(_ beverage: Beverage) {
        desk.pour(beverage, ml: beverage.sizeMl, goalMl: goalMl, water: water, log: log, context: context)
    }

    private func turnOnReminders() {
        isAsking = true
        Task {
            settings.remindersEnabled = await Reminders.requestPermission()
            isAsking = false
            finish()
        }
    }

    private func finish() {
        desk.forget()
        Task {
            if !model.entitled { await water.flood() }
            withAnimation(Motion.quick) { model.onboardingDone = true }
            UserDefaults.standard.removeObject(forKey: OnboardingStep.key)
        }
    }
}

private extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}
