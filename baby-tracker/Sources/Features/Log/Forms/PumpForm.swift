import SwiftUI

/// Pumping: one timer beside the bottle it fills, the start, then amounts per side ("Left/Right") or as one total.
struct PumpForm: View {
    @Bindable var draft: LogDraft
    let timerChanged: () -> Void
    @Environment(AppModel.self) private var model
    @State private var editing = false

    private var total: Double? { EntrySummaryDraft.pumpTotal(draft) }
    private var isLR: Bool { draft.pumpMode == "lr" }

    var body: some View {
        FormGroup {
            HStack(spacing: Theme.Spacing.md) {
                // Fills with what is typed below.
                MilkBottle(level: min((total ?? 0) / MilkBottle.full, 1), color: Theme.Milk.breast)
                    .frame(height: Theme.Size.bottle * 0.72)
                    .animation(Motion.fill, value: total)
                VStack(spacing: Theme.Spacing.sm) {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        HStack(spacing: 0) {
                            TimerReadout(seconds: draft.totalSeconds(at: context.date), showsHours: true, isRunning: draft.isRunning)
                            EditTimeButton(label: "Edit pump time", isHidden: draft.isRunning) { editing = true }
                                .padding(.trailing, -Theme.Spacing.sm)
                        }
                    }
                    TimerPill(title: draft.isRunning ? "Stop timer" : "Start timer", isRunning: draft.isRunning, action: toggle)
                        .sensoryFeedback(.impact(weight: .medium), trigger: draft.isRunning)
                }
                .frame(maxWidth: .infinity)
            }
            .dynamicTypeSize(...Theme.Typeface.limit)
            .formBlock(vertical: Theme.Spacing.lg)
            LogDateRow(label: "Start time", date: $draft.start)
            SegmentedPicker(options: [("lr", "Left and right"), ("total", "Total")], selection: $draft.pumpMode)
                .formBlock(vertical: Theme.Spacing.sm)
            if isLR {
                AmountRow(label: "Left side", millilitres: $draft.leftML)
                AmountRow(label: "Right side", millilitres: $draft.rightML)
                TotalRow(value: model.units.volume.format(total ?? 0))
            } else {
                AmountRow(label: "Total amount", millilitres: $draft.amountML)
            }
        }
        .animation(Motion.step, value: isLR)
        .sheet(isPresented: $editing) {
            DurationSheet(title: "Pump time", seconds: draft.leftSeconds + draft.rightSeconds, showsHours: true) { value in
                draft.leftSeconds = value
                draft.rightSeconds = 0
            }
        }
        .onChange(of: draft.pumpMode) { _, mode in
            if mode == "total" {
                let sum = (draft.leftML ?? 0) + (draft.rightML ?? 0)
                if sum > 0 { draft.amountML = sum }
                draft.leftML = nil
                draft.rightML = nil
            } else {
                draft.amountML = nil
            }
        }
    }

    /// Pumping uses one timer; its time is banked on the left so older per-side entries still add up.
    private func toggle() {
        if draft.isRunning { draft.stopTimer() } else { draft.startTimer(.single) }
        timerChanged()
    }
}
