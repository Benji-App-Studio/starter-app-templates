import SwiftUI

/// A number field of the set table: tap − / + for one step, tap the number to type, or drag sideways
/// anywhere on it to scrub, with a selection tick per step. The − / + targets are 28 × 44 so two of
/// them and a weight like 102.5 fit a set row on a 375 pt phone; the whole field is also a drag
/// target, so nothing depends on hitting them exactly.
struct Scrubber: View {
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
    let onChange: (Double?) -> Void

    @State private var text = ""
    @State private var dragBase: Double?
    @State private var lastSteps = 0
    @State private var ticks = 0
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 0) {
            stepButton("Decrease \(label)", systemImage: "minus", direction: -1)
            TextField(label, text: $text, prompt: prompt)
                .font(Theme.Typeface.stepper)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .keyboardType(fractionDigits > 0 ? .decimalPad : .numberPad)
                .focused($isFocused)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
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
        .toolbar {
            if isFocused {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isFocused = false }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var prompt: Text {
        Text(placeholder.map(format) ?? "–")
            .foregroundStyle(Theme.muted)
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
            .font(.caption.weight(.bold))
            .foregroundStyle(Theme.muted)
            .frame(width: Theme.Size.stepButton, height: Theme.Size.fieldHeight)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
    }

    private func clamp(_ raw: Double) -> Double {
        let factor = pow(10, Double(fractionDigits))
        return min(range.upperBound, max(range.lowerBound, (raw * factor).rounded() / factor))
    }

    private func nudge(_ direction: Double) {
        isFocused = false
        ticks += 1
        onChange(clamp((value ?? placeholder ?? 0) + direction * step))
    }

    private func beginScrub() {
        isFocused = false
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
