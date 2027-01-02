import SwiftUI

/// Glasses of water, with two buttons.
struct WaterRow: View {
    let glasses: Int
    let onChange: (Int) -> Void

    var body: some View {
        StepRow(title: "Water", value: glasses, limits: 0...30, text: { $0 == 1 ? "1 glass" : "\($0) glasses" }, onChange: onChange).font(Theme.Typeface.body)
    }
}

/// A number that is typed, in the units of the person. It is saved while it is typed; a number that can't be true is not.
struct MeasureRow: View {
    enum Kind { case weight, temperature }

    let kind: Kind
    /// Kilograms or degrees Celsius.
    let value: Double?
    let metric: Bool
    var focus: FocusState<DayField?>.Binding
    let onChange: (Double?) -> Void
    @State private var text = ""
    @State private var isWrong = false

    private var field: DayField { kind == .weight ? .weight : .temperature }
    private var limits: ClosedRange<Double> { kind == .weight ? 20...350 : 33...43 }
    private var unit: String { kind == .weight ? (metric ? "kg" : "lb") : (metric ? "°C" : "°F") }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FormRow(title: kind == .weight ? "Weight" : "Temperature") {
                HStack(spacing: 6) {
                    TextField("–", text: $text)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .focused(focus, equals: field)
                        .font(Theme.Typeface.strong)
                        .frame(width: 84)
                        .padding(.horizontal, 10)
                        .frame(minHeight: 40)
                        .background(Theme.well, in: .rect(cornerRadius: 12))
                        .accessibilityLabel(kind == .weight ? "Weight in \(unit)" : "Temperature in \(unit)")
                    Text(unit).foregroundStyle(Theme.secondary).frame(minWidth: 26, alignment: .leading)
                }
                .padding(.leading, 12)
            }
            if isWrong { Text("This number can't be right. Please look again.").font(Theme.Typeface.small).foregroundStyle(Theme.danger).padding(.bottom, Theme.Spacing.sm) }
        }
        .font(Theme.Typeface.body)
        .foregroundStyle(Theme.ink)
        .contentShape(.rect)
        .onTapGesture { focus.wrappedValue = field }
        .onAppear { text = shown }
        .onChange(of: value) { if focus.wrappedValue != field { text = shown } }
        .onChange(of: text) { if focus.wrappedValue == field { read() } }
        .onChange(of: focus.wrappedValue) { old, new in if old == field, new != field { text = shown; isWrong = false } }
    }

    private var shown: String {
        guard let value else { return "" }
        let number = kind == .weight ? Units.weightValue(value, metric: metric) : Units.temperatureValue(value, metric: metric)
        return number.formatted(.number.precision(.fractionLength(1...(kind == .temperature && metric ? 2 : 1))).grouping(.never))
    }

    private func read() {
        let clean = text.trimmingCharacters(in: .whitespaces)
        guard !clean.isEmpty else { isWrong = false; return onChange(nil) }
        guard let number = Double(clean.replacing(",", with: ".")) else { isWrong = true; return }
        let stored = kind == .weight ? Units.kilograms(number, metric: metric) : Units.celsius(number, metric: metric)
        // "5" is on the way to "58": nothing is saved yet, and nothing is wrong yet.
        guard limits.contains(stored) else { isWrong = clean.count > 2; return }
        isWrong = false
        onChange(stored)
    }
}

/// Words for the day.
struct NoteCardField: View {
    let text: String
    var focus: FocusState<DayField?>.Binding
    let onChange: (String) -> Void
    @State private var draft = ""

    var body: some View {
        Card(spacing: Theme.Spacing.xs) {
            CardTitle("Note")
            TextField("Write here", text: $draft, axis: .vertical)
                .lineLimit(2...8)
                .focused(focus, equals: .note)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
        }
        .contentShape(.rect)
        .onTapGesture { focus.wrappedValue = .note }
        .onAppear { draft = text }
        .onChange(of: draft) { if draft != text { onChange(draft) } }
    }
}
