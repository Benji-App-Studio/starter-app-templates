import SwiftUI

/// Type an amount or step it by 50 ml (2 oz). Used for a custom drink and for the daily goal.
struct AmountSheet: View {
    let title: String
    let unit: VolumeUnit
    /// Starting value in millilitres, shown in `unit`.
    let initialMl: Int
    let submitTitle: (Int) -> String
    let onSubmit: (Int) -> Void
    var secondary: AmountSheetAction?

    @Environment(\.dismiss) private var dismiss
    /// What is typed, digits only. Read on every keystroke, so the button always shows the number.
    @State private var text = ""
    @State private var nudges = 0
    @FocusState private var isFocused: Bool

    private static let maxDigits = 5

    private var value: Int { Int(text) ?? 0 }

    private var ml: Int {
        value > 0 ? Volume.ml(from: value, in: unit) : 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)

            HStack(spacing: Theme.Spacing.sm) {
                StepButton(title: "Less", systemImage: "minus") { nudge(by: -unit.step) }
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    TextField("Amount", text: $text)
                        .keyboardType(.numberPad)
                        .focused($isFocused)
                        .multilineTextAlignment(.trailing)
                        .font(Theme.Typeface.numeralLarge)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .accessibilityLabel("Amount in \(unit.title.lowercased())")
                    Text(unit.symbol)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.secondary)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.control))
                StepButton(title: "More", systemImage: "plus") { nudge(by: unit.step) }
            }

            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: submitTitle(ml), isEnabled: ml > 0, action: submit)
                if let secondary {
                    Button(secondary.title) {
                        secondary.action()
                        dismiss()
                    }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accentInk)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.medium])
        .presentationBackground(Theme.surface)
        .onAppear(perform: start)
        .onChange(of: text) { _, new in
            let digits = String(new.filter(\.isWholeNumber).prefix(Self.maxDigits))
            if digits != new { text = digits }
        }
        .sensoryFeedback(.selection, trigger: nudges)
    }

    private func start() {
        text = String(Volume.value(initialMl, in: unit))
        isFocused = true
    }

    /// Steps to the next multiple of the unit's step, never below one step.
    private func nudge(by delta: Int) {
        let step = unit.step
        let base = Double(value + delta)
        text = String(max(step, Int((base / Double(step)).rounded()) * step))
        nudges += 1
    }

    private func submit() {
        guard ml > 0 else { return }
        onSubmit(ml)
        dismiss()
    }
}
