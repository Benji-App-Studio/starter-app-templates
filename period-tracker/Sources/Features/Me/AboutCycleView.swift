import SwiftUI

/// What the person said about the cycle. The lengths count until the app has seen enough.
struct AboutCycleView: View {
    let diary: Diary
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let isLearned = !diary.book.recentLengths.isEmpty
        SheetPage(title: "About my cycle", note: isLearned ? "The likely dates now come from your own last cycles. These lengths are used only when there are none." : "Used until two of your periods are marked.") {
            RowCard {
                StepRow(title: "Cycle", value: model.cycleLength, limits: CycleBook.shortest...CycleBook.longest, text: \.days) { model.cycleLength = $0 }
                RowLine()
                StepRow(title: "Period", value: model.periodLength, limits: 1...14, text: \.days) { model.periodLength = $0 }
                RowLine()
                Toggle("About the same each time", isOn: answer(AnswerKey.regular, on: "yes", off: "no", usual: true)).frame(minHeight: Theme.Size.row)
            }
            RowCard {
                Toggle("The pill or other hormones", isOn: answer(AnswerKey.birthControl, on: "yes", off: "no", usual: false)).frame(minHeight: Theme.Size.row)
                if model.canShowFertile(diary.today) {
                    RowLine()
                    Toggle("Show likely fertile days", isOn: $model.showsFertility).frame(minHeight: Theme.Size.row)
                }
            }
            if model.usesHormones {
                Text("With hormones there are no fertile days to guess, so the flower shows none.").font(Theme.Typeface.small).foregroundStyle(Theme.secondary).padding(.horizontal, Theme.Spacing.xs)
            }
            RowCard {
                FormRow(title: "Year of birth") {
                    Picker("Year of birth", selection: $model.birthYear) {
                        Text("Not said").tag(Int?.none)
                        ForEach((diary.today.parts.year - 80...diary.today.parts.year - 8).reversed(), id: \.self) { Text(String($0)).tag(Int?.some($0)) }
                    }
                    .rowMenu()
                }
            }
            Card(spacing: Theme.Spacing.sm) {
                CardTitle("Often before my period")
                UsualSymptoms()
            }
        }
        .font(Theme.Typeface.strong)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accentInk)
    }

    private func answer(_ key: String, on: String, off: String, usual: Bool) -> Binding<Bool> {
        Binding { model.answer(key).map { $0 == on } ?? usual } set: { model.setAnswer($0 ? on : off, for: key) }
    }
}

/// Here and on the first start.
struct UsualSymptoms: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        FlowLayout(spacing: Theme.Spacing.xs) {
            ForEach(CycleConfig.pmsOptions) { option in
                let isOn = model.usualSymptoms.contains(option.id)
                ChoiceChip(title: option.title, symbol: CycleConfig.symptom(option.id)?.symbol, isOn: isOn) {
                    let new = isOn ? model.usualSymptoms.filter { $0 != option.id } : model.usualSymptoms + [option.id]
                    model.setAnswer(new.isEmpty ? "none" : new.joined(separator: ","), for: AnswerKey.pms)
                }
            }
        }
    }
}
