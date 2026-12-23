import SwiftUI

/// A number field of the set table: tap − / + for one step, tap the number to type, or drag sideways
/// anywhere on it to scrub, with a selection tick per step. The screen owns the keyboard focus (so its
/// toolbar can offer Next and Done); this field only says which `field` it is.
///
/// The − / + buttons are 28 pt wide and 44 pt tall so two of them and a weight like 102.5 fit a set
/// row on a 375 pt phone; the whole field is also a drag target, so nothing depends on hitting them
/// exactly. VoiceOver reads the field as one adjustable element: swipe up or down to step, double-tap
/// to type.
struct Scrubber<Field: Hashable>: View {
    /// The value in display units, nil when the field is empty.
    let value: Double?
    /// Shown faintly when there is no value: last session's number.
    let placeholder: Double?
    let step: Double
    let range: ClosedRange<Double>
    let fractionDigits: Int
    /// "Set 2 weight in kg".
    let label: String
    var isDone = false
    let focus: FocusState<Field?>.Binding
    let field: Field
    let onChange: (Double?) -> Void

    @State private var text = ""
    @State private var dragBase: Double?
    @State private var lastSteps = 0
    @State private var ticks = 0

    private var isFocused: Bool { focus.wrappedValue == field }

    var body: some View {
        HStack(spacing: 0) {
            stepButton("Decrease \(label)", systemImage: "minus", direction: -1)
            TextField(label, text: $text, prompt: prompt)
                .font(Theme.Typeface.stepper)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .keyboardType(fractionDigits > 0 ? .decimalPad : .numberPad)
                .focused(focus, equals: field)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.field)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            stepButton("Increase \(label)", systemImage: "plus", direction: 1)
        }
        .frame(height: Theme.Size.fieldHeight)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.table)
                .strokeBorder(dragBase != nil || isFocused ? Theme.accent : Theme.hairline, lineWidth: Theme.Line.hairline)
        }
        .opacity(isDone ? Theme.Opacity.done : 1)
        .animation(Motion.quick, value: dragBase != nil)
        .gesture(ScrubGesture(onBegan: beginScrub, onChanged: scrub, onEnded: endScrub))
        .sensoryFeedback(.selection, trigger: ticks)
        .onAppear { text = format(value) }
        .onChange(of: value) { _, new in
            if !isFocused { text = format(new) }
        }
        .onChange(of: text) { _, new in
            if isFocused { commit(new) }
        }
        .onChange(of: isFocused) { _, focused in
            if !focused { text = format(value) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(spokenValue)
        .accessibilityHint("Swipe up or down to change it, or double-tap to type.")
        .accessibilityAdjustableAction(adjust)
        .accessibilityAction { focus.wrappedValue = field }
    }

    /// Last session's number, or a dash; the dash hides while typing so it never sits under the cursor.
    private var prompt: Text {
        Text(placeholder.map(format) ?? (isFocused ? "" : "–"))
            .foregroundStyle(Theme.muted)
    }

    /// "60", or "Empty, last time 60".
    private var spokenValue: String {
        if let value { return format(value) }
        guard let placeholder else { return "Empty" }
        return "Empty, last time \(format(placeholder))"
    }

    private func format(_ number: Double?) -> String {
        number?.formatted(.number.precision(.fractionLength(0...fractionDigits)).grouping(.never)) ?? ""
    }

    /// Typed text is committed on every change, so tapping the check right after typing uses it.
    private func commit(_ raw: String) {
        let normalized = raw.trimmingCharacters(in: .whitespaces).replacing(",", with: ".")
        guard !normalized.isEmpty else {
            if value != nil { onChange(nil) }
            return
        }
        guard let number = Double(normalized) else { return }
        let clamped = clamp(number)
        if clamped != value { onChange(clamped) }
    }

    private func stepButton(_ title: String, systemImage: String, direction: Double) -> some View {
        Button(title, systemImage: systemImage) { nudge(direction) }
            .labelStyle(.iconOnly)
            .font(Theme.Icon.step)
            .foregroundStyle(Theme.muted)
            .frame(width: Theme.Size.stepButton, height: Theme.Size.fieldHeight)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
    }

    private func clamp(_ raw: Double) -> Double {
        let factor = pow(10, Double(fractionDigits))
        return min(range.upperBound, max(range.lowerBound, (raw * factor).rounded() / factor))
    }

    private func releaseFocus() {
        if isFocused { focus.wrappedValue = nil }
    }

    private func nudge(_ direction: Double) {
        releaseFocus()
        ticks += 1
        onChange(clamp((value ?? placeholder ?? 0) + direction * step))
    }

    private func adjust(_ direction: AccessibilityAdjustmentDirection) {
        switch direction {
        case .increment: nudge(1)
        case .decrement: nudge(-1)
        @unknown default: break
        }
    }

    private func beginScrub() {
        releaseFocus()
        dragBase = value ?? placeholder ?? 0
        lastSteps = 0
    }

    private func scrub(_ translation: CGFloat) {
        guard let dragBase else { return }
        let steps = Int((translation / Theme.Size.scrubStep).rounded())
        guard steps != lastSteps else { return }
        lastSteps = steps
        ticks += 1
        onChange(clamp(dragBase + Double(steps) * step))
    }

    private func endScrub() {
        dragBase = nil
    }
}
