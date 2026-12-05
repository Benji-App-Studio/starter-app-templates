import SwiftUI

/// The keypad for bottle, pump and drink amounts, with an mL / fl oz switch and "Use last amount".
struct AmountSheet: View {
    let title: String
    let initialML: Double?
    let lastML: Double?
    let save: (Double?) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var unit: VolumeUnit = .ml

    private let keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0", "⌫"]

    private var value: Double? { Double(text) }

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.lg) {
                SegmentedPicker(options: VolumeUnit.allCases.map { ($0, $0.title) }, selection: $unit)
                    .frame(maxWidth: 220)
                    .onChange(of: unit) { old, new in
                        guard let current = value else { return }
                        let ml = old.millilitres(from: current)
                        text = trimmed(new.display(ml))
                    }

                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(text.isEmpty ? "0" : text)
                        .font(.system(size: 56, weight: .medium, design: .serif).monospacedDigit())
                        .foregroundStyle(text.isEmpty ? Theme.muted : Theme.ink)
                        .contentTransition(.numericText())
                    Text(unit.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.secondary)
                }
                .animation(Motion.quick, value: text)
                .accessibilityElement(children: .combine)

                if let lastML, value == nil {
                    Button {
                        text = trimmed(unit.display(lastML))
                    } label: {
                        Text("Use last amount: \(unit.format(lastML))? \(Text("Yes").foregroundStyle(Theme.accent).bold())")
                            .foregroundStyle(Theme.secondary)
                    }
                    .font(Theme.Typeface.callout)
                    .frame(minHeight: Theme.Size.minTap)
                    .transition(.opacity)
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 3), spacing: Theme.Spacing.sm) {
                    ForEach(keys, id: \.self) { key in
                        Button { press(key) } label: {
                            Group {
                                if key == "⌫" {
                                    Image(systemName: "delete.left")
                                } else {
                                    Text(key)
                                }
                            }
                            .font(.title2.weight(.medium))
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel(key == "⌫" ? "Delete" : key)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(Theme.Spacing.gutter)
            .background(Theme.background)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        save(value.map { unit.millilitres(from: $0) }.flatMap { $0 > 0 ? $0 : nil })
                        model.volumeUnit = unit
                        dismiss()
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: text)
        }
        .presentationDetents([.large])
        .onAppear {
            unit = model.volumeUnit
            if let initialML { text = trimmed(unit.display(initialML)) }
        }
    }

    private func press(_ key: String) {
        switch key {
        case "⌫": if !text.isEmpty { text.removeLast() }
        case ".": if !text.contains(".") { text = text.isEmpty ? "0." : text + "." }
        default:
            guard text.count < 6 else { return }
            text = text == "0" ? key : text + key
        }
    }

    private func trimmed(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never))
    }
}
