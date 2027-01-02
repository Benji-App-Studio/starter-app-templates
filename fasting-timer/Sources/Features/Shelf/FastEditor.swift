import SwiftData
import SwiftUI

/// Add a fast, change one, or delete one. It works on a draft: nothing is saved until Save.
struct FastEditor: View {
    let fast: Fast?
    let day: Int
    let book: FastBook
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(FastLog.self) private var log
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft = FastDraft(protocolID: FastingProtocol.defaultID, startedAt: .now, endedAt: .now)
    @State private var end = Date.now
    @State private var asksDelete = false

    private var isRunning: Bool { fast?.isRunning ?? false }
    private var problem: String? {
        draft.problem(at: clock.now, others: ([book.active].compactMap(\.self) + book.finished).filter { $0 !== fast })
    }
    private var lengths: [FastingProtocol] {
        FastingProtocol.all.filter { $0.id == draft.protocolID || (!$0.isPro || model.entitled) && $0.fastHours <= model.profile.longestHours }
    }

    var body: some View {
        SheetPage(title: fast == nil ? "Add a fast" : isRunning ? "When was it lit?" : "Change the fast") {
            RowCard {
                DatePicker("Start", selection: $draft.startedAt, in: ...Date.now).frame(minHeight: Theme.Size.row)
                if !isRunning {
                    RowLine()
                    DatePicker("End", selection: $end, in: ...Date.now).frame(minHeight: Theme.Size.row)
                }
                RowLine()
                FormRow(title: "Candle") {
                    Picker("Candle", selection: $draft.protocolID) {
                        ForEach(lengths) { Text("\($0.fastHours) hours").tag($0.id) }
                    }
                    .rowMenu()
                }
            }
            .font(Theme.Typeface.strong)
            .foregroundStyle(Theme.ink)
            if let problem {
                ProblemText(problem)
            } else {
                Text(summary).font(Theme.Typeface.note).foregroundStyle(Theme.secondary).padding(.horizontal, Theme.Spacing.xs)
            }
            if !isRunning {
                Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                    CardTitle("How was it?")
                    MoodRow(mood: draft.mood) { draft.mood = $0 }
                }
            }
            if let fast {
                Button { asksDelete = true } label: {
                    RowCard {
                        SettingRow(symbol: "trash", title: isRunning ? "Throw this candle away" : "Delete this fast", color: Theme.danger) { EmptyView() }
                    }
                }
                .buttonStyle(SinkStyle())
                .confirmationDialog(isRunning ? "Throw this candle away?" : "Delete this fast?", isPresented: $asksDelete, titleVisibility: .visible) {
                    Button(isRunning ? "Throw away" : "Delete", role: .destructive) { if log.delete(fast, context: context) { dismiss() } }
                } message: {
                    Text(isRunning ? "The fast stops and is not put on the shelf." : "It goes from the shelf. You can undo it there.")
                }
            }
        } foot: {
            MainButton(title: "Save", action: save).disabled(problem != nil).opacity(problem == nil ? 1 : 0.5)
        }
        .tint(Theme.accentInk)
        .animation(Motion.quick, value: problem)
        .onAppear(perform: load)
        .onChange(of: end) { if !isRunning { draft.endedAt = end } }
    }

    private var summary: String {
        let length = draft.duration(at: clock.now), goal = Double(FastingProtocol.with(id: draft.protocolID).fastHours) * 3600
        if isRunning { return length >= goal ? "It has burned for \(FastFormat.duration(length)). That is all its wax." : "It has burned for \(FastFormat.duration(length)), and is out \(FastFormat.at(draft.startedAt.addingTimeInterval(goal), now: clock.now))." }
        return length >= goal ? "\(FastFormat.duration(length)). The candle burned to the end." : "\(FastFormat.duration(length)) of \(FastFormat.duration(goal))."
    }

    private func load() {
        draft = fast.map(FastDraft.init(fast:)) ?? FastDraft(endingOn: FastCalendar.date(ofDay: day), preferences: preferences, now: .now)
        end = draft.endedAt ?? .now
    }

    private func save() {
        if log.write(draft, into: fast, context: context) { dismiss() }
    }
}
