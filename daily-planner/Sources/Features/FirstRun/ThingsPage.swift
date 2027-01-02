import SwiftUI

/// The first things. Each one goes to the next free time, and the page says which.
struct ThingsPage: View {
    @Binding var picks: [TaskDraft]
    let day: Date
    let today: Date
    let wake: Int
    let bed: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @State private var text = ""
    @FocusState private var writes: Bool

    var body: some View {
        RunPage(title: day == today ? "What is on today?" : "What is on tomorrow?",
                text: "Tap what fits, or write your own. We find a free time.") {
            HStack(spacing: Theme.Spacing.xs) {
                TextField("Your own", text: $text, prompt: Text("Dentist 3pm 45 min").foregroundStyle(Theme.muted))
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .focused($writes)
                    .submitLabel(.done)
                    .onSubmit(addOwn)
                    .frame(minHeight: Theme.Size.target)
                Button("Add", action: addOwn)
                    .font(Theme.Typeface.headline)
                    .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
                    .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .card(padding: Theme.Spacing.xs)
            FlowLayout {
                ForEach(TaskIdea.common) { idea in
                    let chosen = picks.contains { $0.title == idea.title }
                    Button { toggle(idea) } label: {
                        Label(idea.title, systemImage: idea.symbol)
                            .font(Theme.Typeface.subheadline.weight(.semibold))
                            .foregroundStyle(chosen ? Theme.onAccent : Theme.ink)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .frame(minHeight: Theme.Size.target)
                            .background(chosen ? idea.color.color : Theme.surface, in: .rect(cornerRadius: Theme.Radius.chip))
                    }
                    .buttonStyle(PressStyle(scale: 0.95))
                    .accessibilityAddTraits(chosen ? .isSelected : [])
                }
            }
            if !picks.isEmpty {
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(picks.sorted { $0.startMinute < $1.startMinute }, id: \.title) { pick in
                        HStack(spacing: Theme.Spacing.xs) {
                            Image(systemName: pick.symbol).foregroundStyle(pick.color.sign).accessibilityHidden(true)
                            Text(pick.title).font(Theme.Typeface.headline)
                            Spacer(minLength: Theme.Spacing.xs)
                            Text(when(pick)).font(Theme.Typeface.subheadline.monospacedDigit())
                            Button { remove(pick.title) } label: {
                                Image(systemName: "xmark")
                                    .font(.footnote.weight(.bold))
                                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                                    .contentShape(.rect)
                            }
                            .accessibilityLabel("Take \(pick.title) off")
                        }
                        .foregroundStyle(Theme.ink)
                        .padding(.leading, Theme.Spacing.md)
                        .padding(.vertical, 2)
                        .background(pick.color.cloth, in: .rect(cornerRadius: Theme.Radius.control))
                        .transition(reduceMotion ? .opacity : .asymmetric(insertion: .offset(y: -60).combined(with: .opacity), removal: .scale(scale: 0.8).combined(with: .opacity)))
                    }
                }
            }
        }
        .animation(reduceMotion ? Motion.still : Motion.rope, value: picks.map(\.title))
        .sensoryFeedback(.selection, trigger: picks.count)
    }

    private func toggle(_ idea: TaskIdea) {
        if picks.contains(where: { $0.title == idea.title }) { return remove(idea.title) }
        var draft = TaskDraft(day: day, start: 0, color: idea.color, alerts: [])
        draft.title = idea.title
        draft.symbol = idea.symbol
        draft.duration = idea.duration
        draft.startMinute = place(idea.duration, from: idea.around)
        picks.append(draft)
    }

    private func addOwn() {
        let own = QuickText(text, today: today)
        guard !own.title.isEmpty else { return }
        text = ""
        guard !picks.contains(where: { $0.title == own.title }) else { return }
        var draft = TaskDraft(day: own.day ?? day, start: 0, color: TaskColor.allCases[picks.count % TaskColor.allCases.count], alerts: [])
        draft.title = own.title
        draft.symbol = TaskSymbols.guess(for: own.title)
        draft.duration = own.duration ?? 30
        draft.startMinute = own.minute.map { PlanDay.lineMinute($0, bed: bed) } ?? place(draft.duration)
        picks.append(draft)
        // The new cloth hangs below, where the keyboard is.
        writes = false
    }

    /// The day too, when somebody wrote one: "Dentist Friday 3pm".
    private func when(_ pick: TaskDraft) -> String {
        let time = TimeText.clock(pick.startMinute)
        return pick.day == day ? time : "\(TimeText.day(pick.day, today: today)), \(time)"
    }

    private func remove(_ title: String) { picks.removeAll { $0.title == title } }

    /// The next free time after now, or after getting up and a little air on another day.
    private func place(_ length: Int, from wanted: Int = 0) -> Int {
        let soon = day == today ? max(wake + 30, PlanDay.minute(of: model.now, on: today)) : wake + 30
        let others = picks.filter { $0.day == day }.sorted { $0.startMinute < $1.startMinute }.map { $0.makeTask() }
        return LinePlan.firstFree(length, in: others, after: max(soon, wanted), bed: bed)
            ?? LinePlan.firstFree(length, in: others, after: soon, bed: bed) ?? min(soon, bed - 15)
    }
}
