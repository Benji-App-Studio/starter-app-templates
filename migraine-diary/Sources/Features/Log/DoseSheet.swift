import SwiftUI

/// How much of one medication and when, in steps of a half. Removing takes it off the record.
struct DoseSheet: View {
    let item: ItemRef
    @Bindable var draft: LogDraft
    @Environment(\.dismiss) private var dismiss
    @State private var amount: Double = 1
    @State private var takenAt = Date.now

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.lg) {
                HStack(spacing: Theme.Spacing.sm) {
                    stepButton("−1", -1)
                    stepButton("−½", -0.5)
                    VStack(spacing: 0) {
                        Text(MedTaken(item: item, amount: amount, takenAt: takenAt).amountText)
                            .font(Theme.Typeface.painNumber.monospacedDigit())
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText(value: amount))
                        Text(amount == 1 ? "dose" : "doses")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .frame(minWidth: Theme.Size.thumb * 1.4)
                    .accessibilityElement(children: .combine)
                    stepButton("+½", 0.5)
                    stepButton("+1", 1)
                }
                DatePicker("Taken at", selection: $takenAt, in: ...Date.now)
                    .font(Theme.Typeface.callout)
                    .card()
                Button("Remove from this record", role: .destructive) {
                    draft.removeMedication(item.uid)
                    dismiss()
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                .frame(minHeight: Theme.Size.tapTarget)
                Spacer(minLength: 0)
            }
            .padding(Theme.Spacing.gutter)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(item.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        draft.setDose(item, amount: amount, takenAt: takenAt)
                        dismiss()
                    }
                }
            }
            .motion(Motion.quick, value: amount)
            .sensoryFeedback(.selection, trigger: amount)
            .onAppear {
                if let med = draft.medication(item.uid) {
                    amount = med.amount
                    takenAt = med.takenAt
                }
            }
        }
    }

    private func stepButton(_ title: String, _ change: Double) -> some View {
        Button {
            amount = min(max(amount + change, 0.5), 20)
        } label: {
            Text(title)
                .font(Theme.Typeface.headline.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .background(Theme.well, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(change > 0 ? "Add \(abs(change).formatted()) dose" : "Remove \(abs(change).formatted()) dose")
    }
}
