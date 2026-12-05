import SwiftUI

/// Pumping per side or as one total: timers, start time, total time and amounts.
struct PumpForm: View {
    @Bindable var draft: LogDraft
    let timerChanged: () -> Void
    @Environment(AppModel.self) private var model
    @State private var editing: Side?
    @State private var amountFor: Side?

    private var isLR: Bool { draft.pumpMode == "lr" }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            SegmentedPicker(options: [("lr", "Left/Right"), ("total", "Total")], selection: $draft.pumpMode)
                .disabled(draft.isRunning)
            TimelineView(.periodic(from: .now, by: 1)) { context in
                HStack(spacing: Theme.Spacing.lg) {
                    if isLR {
                        ForEach([Side.left, .right], id: \.self) { side in
                            TimerButton(side: side, seconds: draft.seconds(side, at: context.date), isRunning: draft.timerSide == side,
                                        toggle: { toggle(side) }, edit: { editing = side })
                        }
                    } else {
                        TimerButton(side: .single, seconds: draft.seconds(.single, at: context.date) + draft.rightSeconds,
                                    isRunning: draft.timerSide == .single, toggle: { toggle(.single) }, edit: { editing = .single })
                    }
                }
            }
            .sensoryFeedback(.impact(weight: .medium), trigger: draft.timerSide)

            FormGroup {
                DateRow(label: "Start Time", date: $draft.start)
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    FormRow(label: "Total Time") {
                        Text(Format.duration(TimeInterval(draft.totalSeconds(at: context.date))))
                            .font(Theme.Typeface.body.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                    }
                }
            }
            FormGroup {
                if isLR {
                    ValueRow(label: "Left Side Amount", value: draft.leftML.map(model.volumeUnit.format)) { amountFor = .left }
                    ValueRow(label: "Right Side Amount", value: draft.rightML.map(model.volumeUnit.format)) { amountFor = .right }
                    FormRow(label: "Total") {
                        Text(EntrySummaryDraft.pumpTotal(draft).map(model.volumeUnit.format) ?? "–")
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                    }
                } else {
                    ValueRow(label: "Total Amount", value: draft.amountML.map(model.volumeUnit.format)) { amountFor = .single }
                }
            }
        }
        .animation(Motion.step, value: isLR)
        .sheet(item: $editing) { side in
            DurationSheet(title: side == .single ? "Pump time" : "\(side.title) side",
                          seconds: side == .right ? draft.rightSeconds : draft.leftSeconds + (side == .single ? draft.rightSeconds : 0)) { value in
                if side == .right {
                    draft.rightSeconds = value
                } else {
                    draft.leftSeconds = value
                    if side == .single { draft.rightSeconds = 0 }
                }
            }
        }
        .sheet(item: $amountFor) { side in
            AmountSheet(title: side == .single ? "Total Amount" : "\(side.title) Side Amount",
                        initialML: side == .left ? draft.leftML : side == .right ? draft.rightML : draft.amountML,
                        lastML: nil) { value in
                switch side {
                case .left: draft.leftML = value
                case .right: draft.rightML = value
                case .single: draft.amountML = value
                }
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

    private func toggle(_ side: Side) {
        if draft.timerSide == side { draft.stopTimer() } else { draft.startTimer(side) }
        timerChanged()
    }
}
