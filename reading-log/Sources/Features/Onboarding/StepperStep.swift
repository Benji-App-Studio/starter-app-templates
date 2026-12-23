import SwiftUI

/// A number set with minus and plus, or typed into the box: books a year, minutes a day.
struct StepperStep: View {
    let step: OnboardingStep
    let field: StepperField
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @State private var text = ""
    @FocusState private var isTyping: Bool

    private var value: Int {
        switch field {
        case .yearlyBooks: model.yearlyBooks
        case .dailyMinutes: model.dailyGoal
        }
    }

    var body: some View {
        StepScaffold {
            // The art folds away while the number pad is up, so the box stays clear of Continue.
            if !isTyping {
                Image(art: .quillShelf)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: Theme.Size.heroArt)
                    .accessibilityHidden(true)
                    .transition(.opacity)
            }
            Text(step.text)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: Theme.Spacing.sm) {
                TextField("", text: $text)
                    .keyboardType(.numberPad)
                    .focused($isTyping)
                    .font(Theme.Typeface.bigNumber)
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                    .frame(minWidth: Theme.Size.stepperBox)
                    .fixedSize()
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.row)
                            .strokeBorder(isTyping ? Theme.accent : Theme.hairline,
                                          lineWidth: isTyping ? Theme.Stroke.selected : Theme.Stroke.hairline)
                    }
                    .accessibilityLabel(field.unit)
                Text(field.unit)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }

            HStack(spacing: 0) {
                stepButton("minus", label: "Less", by: -field.step)
                Rectangle().fill(Theme.hairline).frame(width: Theme.Stroke.hairline, height: Theme.Spacing.xl)
                stepButton("plus", label: "More", by: field.step)
            }
            .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
        } footer: {
            PrimaryButton(title: "Continue") {
                isTyping = false
                onNext()
            }
        }
        .animation(Motion.quick, value: isTyping)
        .onAppear { text = String(value) }
        .onChange(of: text) { _, new in typed(new) }
        .onChange(of: isTyping) { _, typing in
            if !typing { text = String(value) }
        }
        .sensoryFeedback(trigger: value) { old, new in new > old ? .increase : .decrease }
    }

    private func stepButton(_ symbol: String, label: String, by amount: Int) -> some View {
        Button {
            isTyping = false
            set(value + amount)
            withAnimation(Motion.quick) { text = String(value) }
        } label: {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.primaryButton)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private func typed(_ new: String) {
        let digits = new.filter(\.isNumber)
        if digits != new { text = digits }
        if let number = Int(digits) { set(number) }
    }

    private func set(_ number: Int) {
        let clamped = min(max(number, field.range.lowerBound), field.range.upperBound)
        switch field {
        case .yearlyBooks: model.yearlyBooks = clamped
        case .dailyMinutes: model.dailyGoal = clamped
        }
    }
}
