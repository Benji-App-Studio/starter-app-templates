import SwiftUI

/// Pumping: one timer, start and total time, then amounts per side ("Left/Right") or as one total.
struct PumpForm: View {
    @Bindable var draft: LogDraft
    let timerChanged: () -> Void
    @Environment(AppModel.self) private var model
    @State private var editing = false

    private var isLR: Bool { draft.pumpMode == "lr" }

    var body: some View {
        FormGroup {
            VStack(spacing: Theme.Spacing.md) {
                LogSegmented(options: [("lr", "Left/Right"), ("total", "Total")], selection: $draft.pumpMode)
                    .padding(.horizontal, -Theme.Spacing.xs)
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    HStack(spacing: 0) {
                        TimerReadout(seconds: draft.totalSeconds(at: context.date), showsHours: true, isRunning: draft.isRunning)
                        EditTimeButton(label: "Edit pump time", isHidden: draft.isRunning) { editing = true }
                            .padding(.trailing, -Theme.Spacing.sm)
                    }
                }
                TimerPill(title: draft.isRunning ? "Stop Timer" : "Start Timer", isRunning: draft.isRunning, action: toggle)
                    .sensoryFeedback(.impact(weight: .medium), trigger: draft.isRunning)
            }
            .ledgerSection(vertical: Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.md)

            LogDateRow(label: "Start Time", date: $draft.start)
            TimelineView(.periodic(from: .now, by: 1)) { context in
                FormRow(label: "Total Time") {
                    Text(Format.duration(TimeInterval(draft.totalSeconds(at: context.date))))
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText())
                }
            }
            if isLR {
                AmountRow(label: "Left Side Amount", millilitres: $draft.leftML)
                AmountRow(label: "Right Side Amount", millilitres: $draft.rightML)
                TotalRow(value: EntrySummaryDraft.pumpTotal(draft).map(model.volumeUnit.format))
            } else {
                AmountRow(label: "Total Amount", millilitres: $draft.amountML)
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
