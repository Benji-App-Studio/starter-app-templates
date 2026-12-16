import SwiftUI

/// "How much did a pack of cigarettes cost?" — a small currency box and the amount. The page opens on
/// the currency wheel; "Finish" moves on to the amount on the decimal pad.
struct PackCostStep: View {
    let flow: OnboardingFlow
    let onContinue: () -> Void
    @State private var amount: Double?
    @State private var picksCurrency = true
    @FocusState private var focused: Bool

    private var isValid: Bool { amount.map(UserProfile.packCostRange.contains) ?? false }

    var body: some View {
        @Bindable var flow = flow
        QuizPage(question: "How much did a pack of cigarettes cost?", canContinue: isValid, onContinue: submit) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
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
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(Motion.step, value: picksCurrency)
        .sensoryFeedback(.selection, trigger: flow.draft.currencyCode)
        .onChange(of: focused) { _, isFocused in
            if isFocused { picksCurrency = false }
        }
        .onAppear(perform: load)
    }

    private func load() {
        amount = flow.draft.packCost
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
        flow.draft.packCost = amount
        onContinue()
    }
}
