import SwiftData
import SwiftUI

/// After a fast: how long it was, how it felt, and the way back when the candle was blown out by mistake.
struct DoneView: View {
    let fast: Fast
    @Environment(FastLog.self) private var log
    @Environment(Candle.self) private var candle
    @Environment(Navigator.self) private var navigator
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    private var length: TimeInterval { fast.duration(at: .now) }
    private var over: TimeInterval { length - fast.goalInterval }

    var body: some View {
        SheetPage(title: FastFormat.duration(length), note: note) {
            Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                CardTitle("How was it?")
                MoodRow(mood: fast.mood) { log.rate(fast, mood: $0, context: context) }
            }
            RowCard {
                Button { navigator.sheet = .edit(fast, day: clock.today) } label: {
                    SettingRow(symbol: "clock", title: "\(FastFormat.time(fast.startedAt)) to \(FastFormat.time(fast.endedAt ?? .now))", note: "Ended earlier? Change it here.")
                }
                .buttonStyle(SinkStyle())
                RowLine(inset: 40)
                Button(action: relight) {
                    SettingRow(symbol: "flame", title: "Light it again", note: "It burns on as if nothing happened.") { EmptyView() }
                }
                .buttonStyle(SinkStyle())
            }
        } foot: {
            MainButton(title: "Done") { dismiss() }
        }
        .presentationDetents([.fraction(0.7), .large])
    }

    private var note: String {
        if over >= 60 { return "\(FastFormat.duration(over)) longer than your \(fast.goalHours)-hour candle." }
        if over > -60 { return "Your \(fast.goalHours)-hour candle burned to the end." }
        return "Your \(fast.goalHours)-hour candle had \(FastFormat.duration(-over)) left. Every hour counts on the shelf."
    }

    private func relight() {
        dismiss()
        Task {
            try? await Task.sleep(for: .milliseconds(420))
            guard FastLog.running(in: context) == nil else { return }
            guard log.relight(fast, context: context) else { return }
            candle.relight(hours: fast.goalHours, startedAt: fast.startedAt)
        }
    }
}

/// Five small candles, from a bad night to an easy one.
struct MoodRow: View {
    let mood: Int?
    let onPick: (Int?) -> Void
    private let names = ["Very hard", "Hard", "All right", "Good", "Easy"]

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            ForEach(1...5, id: \.self) { value in
                let isOn = mood == value
                Button { onPick(isOn ? nil : value) } label: {
                    VStack(spacing: 6) {
                        MiniCandle(height: 20 + CGFloat(value) * 7, width: 20, isLit: isOn)
                            .frame(height: 78, alignment: .bottom)
                        Text(names[value - 1]).font(Theme.Typeface.mark).lineLimit(1).minimumScaleFactor(0.6)
                    }
                    .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                    .padding(.vertical, Theme.Spacing.xs)
                    .frame(maxWidth: .infinity)
                    .background(isOn ? Theme.well : .clear, in: .rect(cornerRadius: Theme.Radius.tile))
                    .contentShape(.rect)
                }
                .buttonStyle(SinkStyle())
                .accessibilityLabel(names[value - 1])
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: mood)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .sensoryFeedback(.selection, trigger: mood)
    }
}
