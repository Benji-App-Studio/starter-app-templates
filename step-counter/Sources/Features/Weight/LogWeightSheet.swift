import SwiftData
import SwiftUI

/// The weight between − and + with the BMI it gives, then Date and Time rows that open an inline
/// calendar and an inline wheel, one at a time.
struct LogWeightSheet: View {
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \WeightEntry.date, order: .reverse) private var entries: [WeightEntry]
    @State private var kilograms: Double?
    @State private var date = Date.now
    @State private var open: Field?
    @State private var saved = false
    /// Opening the calendar or the wheel lifts the sheet to full height so the picker is never cut off.
    @State private var detent: PresentationDetent = .medium

    private enum Field { case date, time }

    private var value: Double { kilograms ?? entries.first?.kilograms ?? profile.weightKg }
    /// 0.1 kg or 0.2 lb a press.
    private var step: Double { profile.units == .metric ? 0.1 : 0.2 / 2.204_62 }
    private var bmi: Double { value / pow(profile.heightCm / 100, 2) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    ValueStepper(value: Formats.weight(value, units: profile.units), unit: profile.units.weightSymbol,
                                 caption: "BMI \(bmi.formatted(.number.precision(.fractionLength(1))))",
                                 canDecrease: value > 30, canIncrease: value < 300,
                                 decrease: { adjust(-step) }, increase: { adjust(step) })
                        .card(padding: Theme.Spacing.lg)
                    VStack(spacing: 0) {
                        row("Date", value: date.formatted(date: .abbreviated, time: .omitted), field: .date)
                        if open == .date {
                            DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .labelsHidden()
                                .tint(Theme.accent)
                                .transition(.opacity)
                        }
                        Divider().overlay(Theme.hairline)
                        row("Time", value: date.formatted(date: .omitted, time: .shortened), field: .time)
                        if open == .time {
                            DatePicker("Time", selection: $date, in: ...Date.now, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                                .frame(height: Theme.Size.wheel)
                                .frame(maxWidth: .infinity)
                                .clipped()
                                .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                }
                .padding(Theme.Spacing.gutter)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Log weight") { save() }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.background)
            }
            .navigationTitle("Log weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
            }
            .sensoryFeedback(.selection, trigger: kilograms)
            .sensoryFeedback(.selection, trigger: open)
            .sensoryFeedback(.success, trigger: saved)
            .onChange(of: open) { if open != nil { detent = .large } }
        }
        .presentationDetents([.medium, .large], selection: $detent)
    }

    /// Title on the left, the value in a capsule on the right that turns accent while its picker is open.
    private func row(_ title: String, value: String, field: Field) -> some View {
        let isOpen = open == field
        return Button {
            withAnimation(Motion.gated(Motion.step, reduceMotion: reduceMotion)) {
                open = isOpen ? nil : field
            }
        } label: {
            // At accessibility sizes the value drops under its title instead of wrapping beside it.
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
                : AnyLayout(HStackLayout())
            layout {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.sm) }
                Text(value)
                    .font(Theme.Typeface.body)
                    .monospacedDigit()
                    .foregroundStyle(isOpen ? Theme.accent : Theme.ink)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(isOpen ? Theme.accentSoft : Theme.raised, in: .rect(cornerRadius: Theme.Radius.chip))
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.fieldRow, alignment: .leading)
            .padding(.vertical, typeSize.isAccessibilitySize ? Theme.Spacing.sm : 0)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(value)")
        .accessibilityHint(isOpen ? "Hides the picker" : "Shows a picker")
        .accessibilityAddTraits(isOpen ? .isSelected : [])
    }

    private func adjust(_ delta: Double) {
        withAnimation(Motion.quick) { kilograms = (value + delta) }
    }

    private func save() {
        context.insert(WeightEntry(date: date, kilograms: (value * 10).rounded() / 10))
        try? context.save()
        if date >= (entries.first?.date ?? .distantPast) { profile.weightKg = value }
        saved = true
        dismiss()
    }
}
