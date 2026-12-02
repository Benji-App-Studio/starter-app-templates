import SwiftData
import SwiftUI

/// Type units a day or the daily cost, or step it with − and +. The field sits at the top and Save is
/// pinned above the keyboard, so neither is ever covered; the line under the field gives the range,
/// or says what is wrong and how to fix it. Saving also updates the live counter.
struct AmountSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let amount: HabitAmount
    @State private var text = ""
    @State private var nudges = 0
    @FocusState private var isFocused: Bool

    private var decimalSeparator: String { Locale.current.decimalSeparator ?? "." }
    private var value: Double? { amount.parse(text) }
    private var isValid: Bool { value.map(amount.range.contains) ?? false }

    /// Nil while the field is empty: nothing typed yet is not a mistake.
    private var problem: String? {
        guard let value, !isValid else { return nil }
        let habit = model.profile.habit.habit
        return value < amount.range.lowerBound
            ? amount.tooLow(habit: habit)
            : amount.tooHigh(habit: habit, currency: model.profile.currency)
    }

    private var help: String {
        amount.help(habit: model.profile.habit.habit, currency: model.profile.currency)
    }

    private var saveTitle: String {
        guard let value, isValid else { return "Save" }
        return "Save \(amount.label(value, habit: model.profile.habit.habit, currency: model.profile.currency))"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    if typeSize.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            AmountField(amount: amount, text: $text, problem: problem, help: help, isFocused: $isFocused, onSubmit: save)
                            HStack(spacing: Theme.Spacing.xs) {
                                StepperKey(title: "Less", systemImage: "minus", isEnabled: canStep(-1)) { nudge(-1) }
                                StepperKey(title: "More", systemImage: "plus", isEnabled: canStep(1)) { nudge(1) }
                            }
                        }
                    } else {
                        HStack(spacing: Theme.Spacing.xs) {
                            StepperKey(title: "Less", systemImage: "minus", isEnabled: canStep(-1)) { nudge(-1) }
                            AmountField(amount: amount, text: $text, problem: problem, help: help, isFocused: $isFocused, onSubmit: save)
                            StepperKey(title: "More", systemImage: "plus", isEnabled: canStep(1)) { nudge(1) }
                        }
                    }
                    FieldMessage(text: problem ?? help, isProblem: problem != nil)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(title: saveTitle, isEnabled: isValid, action: save)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
            }
            .navigationTitle(amount.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: cancel)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done", action: hideKeyboard)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.card)
        .onAppear(perform: start)
        .onChange(of: text) { _, new in
            let kept = filtered(new)
            if kept != new { text = kept }
        }
        .sensoryFeedback(.selection, trigger: nudges)
    }

    private func start() {
        text = amount.text(amount.value(in: model.profile))
        isFocused = true
    }

    /// Keeps digits and, for money, one decimal separator with at most two decimals.
    private func filtered(_ input: String) -> String {
        var whole = ""
        var fraction: String?
        for character in input {
            if character.isWholeNumber {
                if fraction == nil {
                    if whole.count < amount.maxWholeDigits { whole.append(character) }
                } else if let current = fraction, current.count < amount.maxFractionDigits {
                    fraction = current + String(character)
                }
            } else if amount.maxFractionDigits > 0, fraction == nil, String(character) == decimalSeparator || character == "." || character == "," {
                fraction = ""
            }
        }
        guard let fraction else { return whole }
        return whole + decimalSeparator + fraction
    }

    private func canStep(_ direction: Int) -> Bool {
        let current = value ?? amount.value(in: model.profile)
        return amount.stepped(current, by: direction, in: model.profile) != current
    }

    private func nudge(_ direction: Int) {
        let current = min(amount.range.upperBound, max(amount.range.lowerBound, value ?? amount.value(in: model.profile)))
        text = amount.text(amount.stepped(current, by: direction, in: model.profile))
        nudges += 1
    }

    private func save() {
        guard let value, isValid else { return }
        model.updateProfile { amount.apply(value, to: &$0) }
        CounterStore.updateCurrentRates(model.profile, in: context)
        dismiss()
    }

    private func hideKeyboard() {
        isFocused = false
    }

    private func cancel() {
        dismiss()
    }
}
