import SwiftUI

/// Type an amount or step it by 50 ml (2 oz). Used for a custom drink and for the daily goal. The
/// field sits at the top and the button is pinned above the keyboard, so neither is ever covered;
/// the line under the field gives the allowed range, or says what is wrong and how to fix it.
struct AmountSheet: View {
    let title: String
    let unit: VolumeUnit
    /// Starting value in millilitres, shown in `unit`.
    let initialMl: Int
    let limits: AmountLimits
    let submitTitle: (Int) -> String
    let onSubmit: (Int) -> Void
    var secondary: AmountSheetAction?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// What is typed, digits only. Read on every keystroke, so the button always shows the number.
    @State private var text = ""
    @State private var nudges = 0
    @FocusState private var isFocused: Bool

    private static let maxDigits = 5

    private var value: Int { Int(text) ?? 0 }

    /// The limits in the person's unit; the smallest is never below 1.
    private var minValue: Int { max(1, Volume.value(limits.minMl, in: unit)) }
    private var maxValue: Int { Volume.value(limits.maxMl, in: unit) }

    private var isValid: Bool { (minValue...maxValue).contains(value) }

    /// What is submitted: the typed amount in millilitres, kept inside the limits so a rounded ounce
    /// value never lands a millilitre outside them.
    private var ml: Int {
        guard isValid else { return 0 }
        return min(limits.maxMl, max(limits.minMl, Volume.ml(from: value, in: unit)))
    }

    /// Nil while the field is empty (nothing typed yet is not a mistake).
    private var problem: String? {
        guard !text.isEmpty, !isValid else { return nil }
        return value < minValue
            ? limits.tooLow(Volume.amount(limits.minMl, in: unit))
            : limits.tooHigh(Volume.amount(limits.maxMl, in: unit))
    }

    private var help: String {
        limits.help(Volume.amount(limits.minMl, in: unit), Volume.amount(limits.maxMl, in: unit))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, Theme.Spacing.xs)

                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        field
                        HStack(spacing: Theme.Spacing.sm) {
                            lessButton
                            moreButton
                        }
                    }
                } else {
                    HStack(spacing: Theme.Spacing.sm) {
                        lessButton
                        field
                        moreButton
                    }
                }

                FieldMessage(text: problem ?? help, isProblem: problem != nil)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: submitTitle(ml), isEnabled: isValid, action: submit)
                if let secondary {
                    Button(secondary.title) {
                        secondary.action()
                        dismiss()
                    }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accentInk)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                    .contentShape(.rect)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.surface)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done", action: hideKeyboard)
                    .font(Theme.Typeface.headline)
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.surface)
        .onAppear(perform: start)
        .onChange(of: text) { _, new in
            let digits = String(new.filter(\.isWholeNumber).prefix(Self.maxDigits))
            if digits != new { text = digits }
        }
        .onChange(of: problem) { _, new in
            if let new {
                AccessibilityNotification.Announcement(new).post()
            }
        }
        .sensoryFeedback(.selection, trigger: nudges)
    }

    private var field: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            TextField("Amount", text: $text)
                .keyboardType(.numberPad)
                .focused($isFocused)
                .multilineTextAlignment(.trailing)
                .font(Theme.Typeface.numeralLarge)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .accessibilityLabel("Amount in \(unit.title.lowercased())")
                .accessibilityHint(problem ?? help)
            Text(unit.symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.secondary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
        .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(problem == nil ? Color.clear : Theme.destructive, lineWidth: Theme.Stroke.selected)
        }
        .animation(Motion.quick, value: problem == nil)
    }

    private var lessButton: some View {
        StepButton(title: "\(unit.step) \(unit.symbol) less", systemImage: "minus") {
            nudge(by: -unit.step)
        }
    }

    private var moreButton: some View {
        StepButton(title: "\(unit.step) \(unit.symbol) more", systemImage: "plus") {
            nudge(by: unit.step)
        }
    }

    private func start() {
        text = String(min(maxValue, max(minValue, Volume.value(initialMl, in: unit))))
        isFocused = true
    }

    /// Steps to the next multiple of the unit's step, kept inside the limits.
    private func nudge(by delta: Int) {
        let step = Double(unit.step)
        let lowest = Int((Double(minValue) / step).rounded(.up) * step)
        let highest = Int((Double(maxValue) / step).rounded(.down) * step)
        let stepped = Int((Double(value + delta) / step).rounded() * step)
        text = String(min(highest, max(lowest, stepped)))
        nudges += 1
    }

    private func hideKeyboard() {
        isFocused = false
    }

    private func submit() {
        guard isValid else { return }
        onSubmit(ml)
        dismiss()
    }
}
