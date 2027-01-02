import SwiftData
import SwiftUI

/// Under the flower: how today is, what is usual on these days, and one thing that can help.
struct TodayCards: View {
    let diary: Diary
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context

    private var log: DayLog? { diary.logs[diary.today] }
    private var phase: CycleBook.Phase? { diary.book.info(for: diary.today).phase }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if let note = diary.book.note { NoteCard(text: CycleWords.note(note)) }
            feelings
            usual
            CareCard(phase: phase, isPro: model.entitled, isChild: model.isChild(diary.today), hidesFertile: !model.canShowFertile(diary.today))
            Text("Likely days are an estimate from your own dates. Never use them as birth control.")
                .font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
                .padding(.horizontal, Theme.Spacing.xs)
        }
    }

    private var feelings: some View {
        Card(spacing: Theme.Spacing.sm) {
            CardTitle("How are you today?")
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(CycleConfig.moods) { mood in
                    ChoiceChip(title: mood.title, symbol: mood.symbol, isOn: log?.moods.contains(mood.id) ?? false) {
                        DayLogs.change(diary.today, in: context) { $0.toggle(mood.id, in: \.moods) }
                    }
                }
            }
        }
    }

    @ViewBuilder private var usual: some View {
        let habits = diary.habits(around: diary.today).prefix(3)
        if !habits.isEmpty {
            RowCard(title: "On these days, often") {
                ForEach(Array(habits.enumerated()), id: \.element.id) { index, habit in
                    if index > 0 { RowLine(inset: 40) }
                    symptomRow(habit.symptom, note: "In \(habit.times) of your last \(habit.of) cycles")
                }
            }
        } else if case .waiting(let days) = diary.book.status, days <= 7, !model.usualSymptoms.isEmpty {
            RowCard(title: "Before your period, often") {
                ForEach(Array(model.usualSymptoms.prefix(3).compactMap(CycleConfig.symptom).enumerated()), id: \.element.id) { index, symptom in
                    if index > 0 { RowLine(inset: 40) }
                    symptomRow(symptom, note: "You told us at the start")
                }
            }
        }
    }

    private func symptomRow(_ symptom: Symptom, note: String) -> some View {
        let isOn = (log?.level(of: symptom.id) ?? 0) > 0
        return Button {
            DayLogs.change(diary.today, in: context) { $0.setLevel(isOn ? 0 : 2, for: symptom.id) }
        } label: {
            SettingRow(symbol: symptom.symbol, title: symptom.title, note: note) {
                Text(isOn ? "Today too" : "Add").font(Theme.Typeface.note.weight(.semibold)).foregroundStyle(isOn ? Theme.leaf : Theme.accentInk)
            }
        }
        .buttonStyle(SinkStyle())
        .accessibilityHint(isOn ? "Takes it away from today" : "Writes it for today")
    }
}

/// Something that is worth a word with a doctor, in calm words.
struct NoteCard: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: "stethoscope").font(.body.weight(.semibold)).foregroundStyle(Theme.leaf).frame(width: 28).accessibilityHidden(true)
            Text(text).font(Theme.Typeface.note).foregroundStyle(Theme.ink).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
    }
}

/// One routine with Posy and one read that fit these days.
struct CareCard: View {
    let phase: CycleBook.Phase?
    let isPro: Bool
    let isChild: Bool
    let hidesFertile: Bool
    @Environment(Navigator.self) private var navigator

    var body: some View {
        let routine = RoutineLibrary.sorted(for: phase)[0]
        let read = ArticleLibrary.sorted(for: phase, isChild: isChild, hidesFertile: hidesFertile).first
        RowCard(title: "Good for these days") {
            Button { navigator.play(routine, isPro: isPro) } label: { RoutineRow(routine: routine, isPro: isPro) }.buttonStyle(SinkStyle())
            if let read {
                RowLine()
                Button { navigator.sheet = .read(read) } label: { SettingRow(symbol: "text.book.closed", title: read.title) }.buttonStyle(SinkStyle())
            }
            RowLine()
            Button { navigator.sheet = .care } label: { SettingRow(symbol: "leaf", title: "All routines and reads") }.buttonStyle(SinkStyle())
        }
    }
}
