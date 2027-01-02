import SwiftData
import SwiftUI

/// "I ate my last bite earlier": the candle is lit with the time that has passed already burned away.
struct LateStartView: View {
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(FastLog.self) private var log
    @Environment(Candle.self) private var candle
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var fasts: [Fast]
    @State private var start = Date.now.addingTimeInterval(-3600)

    private var draft: FastDraft { FastDraft(protocolID: preferences.protocolID, startedAt: start, endedAt: nil) }

    var body: some View {
        SheetPage(title: "When was your last bite?") {
            RowCard {
                DatePicker("Last bite", selection: $start, in: Date.now.addingTimeInterval(-72 * 3600)...Date.now)
                    .datePickerStyle(.compact)
                    .frame(minHeight: Theme.Size.row)
                RowLine()
                FormRow(title: "Burned already") { Text(FastFormat.duration(draft.duration(at: clock.now))).foregroundStyle(Theme.secondary) }
                RowLine()
                FormRow(title: "Out") {
                    Text(FastFormat.moment(start.addingTimeInterval(Double(preferences.plan.fastHours) * 3600), now: clock.now)).foregroundStyle(Theme.secondary)
                }
            }
            .font(Theme.Typeface.strong)
            .foregroundStyle(Theme.ink)
            if let problem { ProblemText(problem) }
        } foot: {
            MainButton(title: "Light the candle", action: light).disabled(problem != nil).opacity(problem == nil ? 1 : 0.5)
        }
        .presentationDetents([.medium, .large])
        .onAppear { start = suggestion }
    }

    private var problem: String? { draft.problem(at: .now, others: fasts) }

    /// The usual time when it was in the last hours, or an hour ago.
    private var suggestion: Date {
        let usual = FastCalendar.nextOccurrence(hour: preferences.startHour, minute: preferences.startMinute, after: clock.now.addingTimeInterval(-86_400))
        return clock.now.timeIntervalSince(usual) < 12 * 3600 && usual < clock.now ? usual : clock.now.addingTimeInterval(-3600)
    }

    private func light() {
        let start = start
        dismiss()
        Task {
            try? await Task.sleep(for: .milliseconds(420))
            guard log.light(preferences.plan, at: start, context: context) != nil else { return }
            candle.light(startedAt: start)
            preferences.hasStartedFast = true
        }
    }
}

/// What is wrong, right under the field that can fix it.
struct ProblemText: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Label(text, systemImage: "exclamationmark.circle.fill")
            .font(Theme.Typeface.note.weight(.medium))
            .foregroundStyle(Theme.danger)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.Spacing.xs)
    }
}
