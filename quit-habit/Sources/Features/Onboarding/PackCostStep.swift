import SwiftUI

/// "How much did a pack of cigarettes cost?": the amount, and a small box with the currency of the
/// phone's region. The box opens a wheel to change it.
struct PackCostStep: View {
    let flow: OnboardingFlow
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var amount: Double?
    @State private var picksCurrency = false
    @FocusState private var focused: Bool

    private var isValid: Bool { amount.map(UserProfile.packCostRange.contains) ?? false }

    var body: some View {
        @Bindable var flow = flow
        QuizPage(question: "How much did a pack of cigarettes cost?", canContinue: isValid, onContinue: submit) {
            GustStack(spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.sm) {
                    Button(action: openCurrency) {
                        Text(Currency.symbol(for: flow.draft.currencyCode))
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.accentInk)
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Scale.hero)
                            .frame(minWidth: Theme.Size.field, minHeight: Theme.Size.field)
                            .padding(.horizontal, Theme.Spacing.xxs)
                            .selectionOutline(picksCurrency)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Currency, \(flow.draft.currencyCode)")
                    .accessibilityHint("Opens the currency wheel")
                    TextField("10.00", value: $amount, format: .number.precision(.fractionLength(0...2)))
                        .keyboardType(.decimalPad)
                        .focused($focused)
                        .entryField(isFocused: focused)
                        .accessibilityLabel("Price of a pack")
                }
                if let amount, !UserProfile.packCostRange.contains(amount) {
                    FieldMessage(text: "Enter a price from 0.10 to 500.", isProblem: true)
                }
            }
        } dock: {
            if picksCurrency {
                WheelDock(trailingTitle: "Finish", onTrailing: finishCurrency) {
                    Picker("Currency", selection: $flow.draft.currencyCode) {
                        ForEach(Currency.codes, id: \.self) { code in
                            Text("\(Currency.symbol(for: code))  \(code)").tag(code)
                        }
                    }
                    .pickerStyle(.wheel)
                }
                .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .animation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion), value: picksCurrency)
        .sensoryFeedback(.selection, trigger: flow.draft.currencyCode)
        .onChange(of: focused) { _, isFocused in
            if isFocused { picksCurrency = false }
        }
        .onAppear(perform: load)
        .focusAfterArrival($focused)
    }

    private func load() {
        if flow.entered.contains(.packCost) { amount = flow.draft.packCost }
    }

    private func openCurrency() {
        focused = false
        picksCurrency = true
    }

    private func finishCurrency() {
        picksCurrency = false
        focused = true
    }

    private func submit() {
        guard let amount, isValid else { return }
        flow.enter(.packCost) { $0.packCost = amount }
    }
}
