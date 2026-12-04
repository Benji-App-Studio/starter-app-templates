import SwiftUI

/// "How much did a pack of cigarettes cost?" — currency menu and amount.
struct PackCostStep: View {
    let flow: OnboardingFlow
    let onContinue: () -> Void
    @State private var amount: Double?
    @FocusState private var focused: Bool

    private var isValid: Bool { amount.map(UserProfile.packCostRange.contains) ?? false }

    var body: some View {
        @Bindable var flow = flow
        QuizPage(question: "How much did a pack of cigarettes cost?", canContinue: isValid, onContinue: submit) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.sm) {
                    Menu {
                        Picker("Currency", selection: $flow.draft.currencyCode) {
                            ForEach(Currency.codes, id: \.self) { code in
                                Text("\(code) \(Currency.symbol(for: code))").tag(code)
                            }
                        }
                    } label: {
                        HStack(spacing: Theme.Spacing.xxs) {
                            Text(flow.draft.currencyCode)
                            Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
                        }
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.accentInk)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.primaryButton)
                        .selectionOutline(false)
                    }
                    .accessibilityLabel("Currency, \(flow.draft.currencyCode)")
                    TextField("10.00", value: $amount, format: .number.precision(.fractionLength(0...2)))
                        .keyboardType(.decimalPad)
                        .focused($focused)
                        .font(Theme.Typeface.numeral)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.primaryButton)
                        .selectionOutline(focused)
                        .accessibilityLabel("Price of a pack")
                }
                if let amount, !UserProfile.packCostRange.contains(amount) {
                    FieldMessage(text: "Enter a price from 0.10 to 500.", isProblem: true)
                }
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        amount = flow.draft.packCost
        focused = true
    }

    private func submit() {
        guard let amount, isValid else { return }
        flow.draft.packCost = amount
        onContinue()
    }
}
