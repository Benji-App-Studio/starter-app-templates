import SwiftData
import SwiftUI

/// Write one day. Every tap is saved at once.
struct DayView: View {
    let diary: Diary
    let first: Day
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var day: Day
    @State private var isForward = true
    @State private var showsAll = false
    /// The symptoms that are offered first. Fixed while the page is open, so nothing moves under the finger.
    @State private var often: [String] = []
    @FocusState private var focus: DayField?

    init(diary: Diary, first: Day) {
        self.diary = diary
        self.first = first
        _day = State(initialValue: first)
    }

    private var log: DayLog? { diary.logs[day] }
    private var isAhead: Bool { day > diary.today }

    var body: some View {
        SheetPage(title: day == diary.today ? "Today" : day.named) {
            steps
            ZStack(alignment: .top) {
                VStack(spacing: Theme.Spacing.md) {
                    if isAhead { ahead } else { cards }
                }
                .id(day)
                .transition(.asymmetric(insertion: .move(edge: isForward ? .trailing : .leading).combined(with: .opacity), removal: .move(edge: isForward ? .leading : .trailing).combined(with: .opacity)))
            }
        } foot: {
            MainButton(title: "Done") { focus = nil; dismiss() }
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear { often = readOften() }
        .sensoryFeedback(.selection, trigger: day)
    }

    private var note: String {
        let info = diary.book.info(for: day)
        let words = [day == diary.today ? day.long : nil, diary.number(of: day).map { "day \($0)" }, CycleWords.name(info, log)?.lowercased()].compactMap(\.self).joined(separator: ", ")
        return words.isEmpty ? day.long : words.prefix(1).uppercased() + words.dropFirst()
    }

    private var steps: some View {
        HStack(spacing: Theme.Spacing.xs) {
            RoundButton(symbol: "chevron.left", name: "Day before") { go(-1) }
            Text(note).font(Theme.Typeface.note.weight(.semibold)).foregroundStyle(Theme.ink).multilineTextAlignment(.center).frame(maxWidth: .infinity)
            RoundButton(symbol: "chevron.right", name: "Day after") { go(1) }.disabled(day >= diary.today).opacity(day >= diary.today ? 0.35 : 1)
        }
    }

    private func go(_ step: Int) {
        focus = nil
        isForward = step > 0
        withAnimation(Motion.slide) { day = day + step }
    }

    private var ahead: some View {
        Card {
            Text("This day has not come yet. You can write it when it is here.").font(Theme.Typeface.body).foregroundStyle(Theme.ink)
        }
    }

    // MARK: Cards

    @ViewBuilder private var cards: some View {
        Card(spacing: Theme.Spacing.sm) {
            CardTitle("Bleeding")
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(CycleConfig.flows) { flow in
                    let level = Int(flow.id) ?? 1
                    let isOn = log?.flow == level && (log?.isPeriod == true || isWhilePregnant)
                    ChoiceChip(title: flow.title, symbol: flow.symbol, isOn: isOn) { setBleeding(isOn ? nil : level) }
                }
            }
            if isWhilePregnant {
                if log?.flow ?? 0 > 0 {
                    Text("Bleeding while you are pregnant: call your doctor or midwife today. With strong pain or a lot of blood, get emergency help now.")
                        .font(Theme.Typeface.note).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
                }
            } else if log?.isPeriod == true {
                FormRow(title: log?.flow == 0 ? "A period day. How strong was it?" : "A period day") { QuietButton(title: "Take it away") { setBleeding(nil) }.padding(.trailing, -Theme.Spacing.md) }
                    .font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
            }
        }
        Card(spacing: Theme.Spacing.sm) {
            CardTitle("Feelings")
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(CycleConfig.moods) { mood in
                    ChoiceChip(title: mood.title, symbol: mood.symbol, isOn: log?.moods.contains(mood.id) ?? false) { change { $0.toggle(mood.id, in: \.moods) } }
                }
            }
        }
        SymptomCard(log: log, often: often, showsAll: $showsAll) { id, level in change { $0.setLevel(level, for: id) } }
        if !model.isChild(diary.today) {
            Card(spacing: Theme.Spacing.sm) {
                CardTitle("Sex")
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(CycleConfig.sexLife) { item in
                        ChoiceChip(title: item.title, isOn: log?.sexLife.contains(item.id) ?? false) { change { Self.toggleSex(item.id, in: $0) } }
                    }
                }
            }
        }
        RowCard {
            WaterRow(glasses: log?.waterGlasses ?? 0) { new in change { $0.waterGlasses = new } }
            RowLine()
            MeasureRow(kind: .weight, value: log?.weightKg, metric: model.isMetric, focus: $focus) { new in change { $0.weightKg = new } }
            RowLine()
            MeasureRow(kind: .temperature, value: log?.temperatureC, metric: model.isMetric, focus: $focus) { new in change { $0.temperatureC = new } }
        }
        NoteCardField(text: log?.note ?? "", focus: $focus) { new in change { $0.note = new } }
    }

    /// What this person writes most comes first.
    private func readOften() -> [String] {
        var ids = diary.oftenSymptoms(since: diary.today - 120).prefix(6).map(\.symptom.id)
        for id in model.usualSymptoms + ["cramps", "headache", "bloating", "fatigue", "backache", "tender"] where !ids.contains(id) && ids.count < 7 { ids.append(id) }
        return ids
    }

    private func change(_ edit: @escaping (DayLog) -> Void) { DayLogs.change(day, in: context, edit) }

    /// Bleeding after the last period of a pregnancy starts no new cycle, or the weeks would begin again.
    private var isWhilePregnant: Bool {
        guard diary.book.input.isPregnant, log?.isPeriod != true, let last = diary.book.current else { return false }
        return day > last.periodEnd
    }

    private func setBleeding(_ level: Int?) {
        if isWhilePregnant { change { $0.flow = level ?? 0 }; return }
        change { log in
            log.isPeriod = level != nil
            log.flow = level ?? 0
        }
        // Somebody who takes a day out of a running period has ended it.
        if level == nil, let start = model.runningStart, day >= start { model.runningStart = nil }
        if level != nil, day == diary.today, model.runningStart == nil {
            let days = diary.logs.values.filter(\.isPeriod).map(\.date) + [day]
            let book = CycleBook(model.cycleInput(periodDays: days, today: diary.today))
            if book.isOnPeriod { model.runningStart = book.current?.start }
        }
    }

    /// "None" and the kinds of sex can't stand side by side.
    private static func toggleSex(_ id: String, in log: DayLog) {
        log.toggle(id, in: \.sexLife)
        guard log.sexLife.contains(id) else { return }
        if id == "none" { log.sexLife.removeAll { $0 == "protected" || $0 == "unprotected" } }
        if id == "protected" || id == "unprotected" { log.sexLife.removeAll { $0 == "none" } }
    }
}

enum DayField: Hashable { case weight, temperature, note }
