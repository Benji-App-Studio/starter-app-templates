import SwiftData
import SwiftUI

/// A new weight for today or an earlier day.
struct WeightSheet: View {
    private enum Field: Hashable { case weight }

    let latest: Double?
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var date = Date.now
    @State private var problem: String?
    @FocusState private var focus: Field?

    private var imperial: Bool { model.answers.imperial }

    var body: some View {
        SheetPage(title: "Your weight") {
            VStack(spacing: 0) {
                NumberField(title: "Weight", unit: imperial ? "lb" : "kg", text: $text, field: Field.weight, focus: $focus, allowsDecimals: true)
                RowLine()
                DatePicker("Day", selection: $date, in: ...Date.now, displayedComponents: .date)
                    .font(Theme.Typeface.strong)
                    .foregroundStyle(Theme.ink)
                    .tint(Theme.accentInk)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 60)
            }
            .card(padding: 0)
            if let problem {
                Text(problem).font(Theme.Typeface.callout).foregroundStyle(Theme.alert).frame(maxWidth: .infinity, alignment: .leading)
            }
        } foot: {
            Button("Save", action: save).buttonStyle(.primary).disabled(text.isEmpty)
        }
        .presentationDetents([.medium, .large])
        .onAppear {
            if let latest { text = Units.number(imperial ? latest * Units.poundsPerKilo : latest) }
            focus = .weight
        }
    }

    /// One weight a day: a second one on the same day takes the place of the first.
    private func save() {
        guard let typed = Units.parse(text), case let kg = imperial ? typed / Units.poundsPerKilo : typed, (30...300).contains(kg) else {
            problem = imperial ? "Type a weight from 66 to 660 lb." : "Type a weight from 30 to 300 kg."
            return
        }
        let all = (try? context.fetch(FetchDescriptor<WeightEntry>())) ?? []
        for entry in all where Calendar.current.isDate(entry.date, inSameDayAs: date) { context.delete(entry) }
        context.insert(WeightEntry(date: date, kg: kg))
        try? context.save()
        dismiss()
    }
}

/// Every weight, to take a wrong one out.
struct WeightListSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \WeightEntry.date, order: .reverse) private var entries: [WeightEntry]

    var body: some View {
        SheetPage(title: "All weights") {
            if entries.isEmpty {
                Text("Nothing here.").font(Theme.Typeface.body).foregroundStyle(Theme.body)
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(entries) { entry in
                        if entry != entries.first { RowLine() }
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(Units.weight(entry.kg, imperial: model.answers.imperial)).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                                Text(entry.date, format: .dateTime.year().month().day()).font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
                            }
                            .accessibilityElement(children: .combine)
                            Spacer()
                            RoundButton(title: "Remove", symbol: "trash", fill: Theme.inset) {
                                withAnimation(Motion.step) { context.delete(entry) }
                                try? context.save()
                            }
                        }
                        .padding(.leading, Theme.Spacing.md)
                        .padding(.trailing, Theme.Spacing.xs)
                        .frame(minHeight: 60)
                    }
                }
                .card(padding: 0)
            }
        }
    }
}
