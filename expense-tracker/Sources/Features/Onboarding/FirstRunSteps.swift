import SwiftData
import SwiftUI

/// The words at the top of a first-run page.
private struct StepTitle: View {
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// A page that scrolls only when it has to.
private struct StepPage<Content: View>: View {
    var spacing = Theme.Spacing.xl
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(spacing: spacing) { content }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.immediately)
        .scrollEdgeEffectHidden(true, for: .top)
    }
}

/// How often money comes in, and from which day.
struct RhythmStep: View {
    @Bindable var run: FirstRun
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let options: [(BudgetFrequency, String)] = [
        (.week, "Every week"), (.fortnight, "Every two weeks"), (.month, "Every month"),
    ]

    var body: some View {
        StepPage {
            StepTitle(title: "How often does money come in?", message: "Your envelopes are filled again in the same rhythm.")
            VStack(spacing: 0) {
                ForEach(options, id: \.0) { option, title in
                    Button {
                        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { run.frequency = option }
                    } label: {
                        HStack {
                            Text(title)
                                .font(Theme.Typeface.body)
                                .fontWeight(run.frequency == option ? .semibold : .regular)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            if run.frequency == option {
                                Image(systemName: "checkmark")
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Theme.accentInk)
                                    .transition(.opacity)
                            }
                        }
                        .frame(minHeight: 60)
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(run.frequency == option ? .isSelected : [])
                    if option != .month { RowRule() }
                }
            }
            .rowsCard()
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                VStack(spacing: 0) {
                    if run.frequency == .month {
                        Row(title: "First day") {
                            Picker("First day", selection: $run.monthStartDay) {
                                ForEach(1...28, id: \.self) { Text($0, format: .number).tag($0) }
                            }
                        }
                    } else {
                        Row(title: "First day") {
                            Picker("First day", selection: $run.firstWeekday) {
                                ForEach(1...7, id: \.self) { Text(Calendar.current.standaloneWeekdaySymbols[$0 - 1]).tag($0) }
                            }
                        }
                        if run.frequency == .fortnight {
                            RowRule()
                            Row(title: "The last payday was") {
                                Picker("The last payday was", selection: lastPayday) {
                                    Text("this week").tag(true)
                                    Text("last week").tag(false)
                                }
                            }
                        }
                    }
                }
                .tint(Theme.accentInk)
                .rowsCard()
                Text("The open one runs \(run.period.start.formatted(.dateTime.month(.abbreviated).day())) to \(run.period.lastDay.formatted(.dateTime.month(.abbreviated).day())).")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.opacity)
                    .padding(.horizontal, Theme.Spacing.md)
            }
        }
    }

    /// True when the open two weeks began in this calendar week.
    private var lastPayday: Binding<Bool> {
        Binding(get: {
            let week = Period.containing(.now, frequency: .week, rules: run.rules)
            return run.period.start == week.start
        }, set: { wantsThisWeek in
            let week = Period.containing(.now, frequency: .week, rules: run.rules)
            if (run.period.start == week.start) != wantsThisWeek { run.shiftsFortnight.toggle() }
        })
    }
}

/// How much there is to hand out. The heap grows with the amount.
struct AmountStep: View {
    @Bindable var run: FirstRun
    @Environment(AppModel.self) private var model
    @State private var picksCurrency = false
    @State private var height: CGFloat = 700
    @FocusState private var typing: Bool

    /// The heap gives way when the keyboard needs the space.
    private var pileHeight: CGFloat { height > 420 ? 92 : height > 340 ? 60 : 0 }

    var body: some View {
        StepPage(spacing: height > 420 ? Theme.Spacing.xl : Theme.Spacing.md) {
            StepTitle(title: "How much is there to spend \(run.frequency.each)?", message: "Your pay after the things you cannot change, or a good guess.")
            if pileHeight > 0 {
                NotePile(part: run.pool > 0 ? min(0.2 + log10(max(run.pool, 1)) / 5, 1) : 0)
                    .frame(width: pileHeight * 1.6, height: pileHeight)
            }
            BigAmountField(label: "Amount", text: $run.amountText, focus: $typing, currency: run.currency)
            Button { picksCurrency = true } label: {
                RowValue(text: Money.name(run.currency), symbol: "chevron.right")
                    .font(Theme.Typeface.callout)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.hit)
                    .background(Theme.fill, in: .capsule)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Currency")
            .accessibilityValue(Money.name(run.currency))
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        .onAppear {
            guard run.amountText.isEmpty else { return }
            // The keyboard comes after the page has arrived, or both jump.
            Task {
                try? await Task.sleep(for: .milliseconds(500))
                typing = true
            }
        }
        .sheet(isPresented: $picksCurrency) {
            NavigationStack {
                CurrencyList(selection: $run.currency)
                    .sheetBar("Currency") { picksCurrency = false }
            }
        }
    }
}

/// Which envelopes to make. A chosen one opens and shows its notes.
struct ChooseStep: View {
    @Bindable var run: FirstRun
    let categories: [Category]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppModel.self) private var model
    @State private var makesOwn = false

    var body: some View {
        StepPage {
            StepTitle(title: "Which envelopes do you want?", message: "Take the things you spend on again and again. You can add more later.")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: typeSize.isAccessibilitySize ? 2 : 3), spacing: Theme.Spacing.md) {
                ForEach(categories) { category in
                    let isOn = run.chosen.contains(category.id)
                    Button { run.chosen.formSymmetricDifference([category.id]) } label: {
                        VStack(spacing: 2) {
                            EnvelopeView(tint: Theme.color(category.colorIndex), level: isOn ? 0.75 : 0, flap: isOn ? 1 : -1)
                                .compositingGroup()
                                .opacity(isOn ? 1 : 0.6)
                                .animation(Motion.unlessReduced(Motion.notes, reduceMotion), value: isOn)
                            Text(category.name)
                                .font(Theme.Typeface.callout.weight(isOn ? .semibold : .regular))
                                .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(category.name)
                    .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
                }
            }
            WashButton(title: "Make your own", symbol: "plus") { makesOwn = true }
        }
        .sensoryFeedback(.selection, trigger: run.chosen) { _, _ in model.haptics }
        .sheet(isPresented: $makesOwn) {
            CategoryEditor(category: nil, kind: .expense, asksBudget: false) { run.chosen.insert($0.id) }
        }
    }
}

/// The money goes into the envelopes. A first split is there already; every tap moves one note.
struct FillStep: View {
    @Bindable var run: FirstRun
    let categories: [Category]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        StepPage(spacing: Theme.Spacing.lg) {
            StepTitle(title: "Fill them", message: run.pool > 0 ? "This is only a first split. Change it until it fits." : "Put in what you want to spend \(run.frequency.each).")
            FillBoard(drafts: $run.drafts, pool: run.pool > 0 ? run.pool : nil, currency: run.currency, each: run.frequency.each)
            if run.pool > 0 {
                QuietButton(title: "Split it for me again") {
                    withAnimation(Motion.unlessReduced(Motion.notes, reduceMotion)) { run.shareOut(categories) }
                }
            }
        }
    }
}

/// One thing to save for. It becomes a savings account, an envelope that fills up.
struct GoalStep: View {
    @Bindable var run: FirstRun
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var height: CGFloat = 700
    @FocusState private var typing: Bool

    /// The envelope gives way to the amount when there is little space.
    private var envelopeWidth: CGFloat { height > 560 ? 150 : height > 470 ? 90 : 0 }

    var body: some View {
        ScrollViewReader { reader in
            StepPage(spacing: height > 560 ? Theme.Spacing.xl : Theme.Spacing.md) {
                StepTitle(title: "Do you save for something?", message: "It gets an envelope of its own. What is left at the end can go in there.")
                if envelopeWidth > 0 {
                    EnvelopeView(tint: Theme.color(3), level: run.goal == nil ? 0 : 0.2, flap: run.goal == nil ? -1 : 1)
                        .frame(width: envelopeWidth)
                        .animation(reduceMotion ? nil : Motion.notes, value: run.goal)
                }
                FlowLayout(spacing: Theme.Spacing.xs, centers: true) {
                    ForEach(FirstRunConfig.goals) { goal in
                        Chip(title: goal.name, symbol: goal.symbol, isSelected: run.goal == goal) {
                            withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { run.goal = run.goal == goal ? nil : goal }
                        }
                    }
                }
                if run.goal != nil {
                    VStack(spacing: 0) {
                        Text("How much do you need?")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.center)
                        BigAmountField(label: "Goal", text: $run.goalText, focus: $typing, currency: run.currency)
                    }
                    .id("amount")
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                }
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
            .onChange(of: run.goal) {
                guard run.goal != nil else { return }
                // With large text the amount is below the edge: bring it up once it is there.
                Task {
                    try? await Task.sleep(for: .milliseconds(80))
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { reader.scrollTo("amount") }
                }
            }
        }
    }
}
