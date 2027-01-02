import SwiftUI

/// Every finished cycle as a pressed flower, and what they say together.
struct HerbariumView: View {
    let diary: Diary
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var report: Report?

    private struct Report: Identifiable { let id = UUID(), text: String }

    private var pressed: [CycleBook.Cycle] { diary.book.finished.reversed() }

    var body: some View {
        Page(title: "Herbarium") {
            RhythmCard(book: diary.book)
            if let note = diary.book.note { NoteCard(text: CycleWords.note(note)) }
            if pressed.isEmpty { empty } else { flowers }
            oftenCard
            BodyCard(diary: diary, metric: model.isMetric)
            RowCard {
                Button {
                    if model.entitled { report = Report(text: CycleReport.text(diary)) } else { navigator.askPrice(.report) }
                } label: {
                    SettingRow(symbol: "stethoscope", title: "A page for your doctor", note: "Dates, averages and symptoms as text", opens: model.entitled ? "square.and.arrow.up" : "lock.fill")
                }
                .buttonStyle(SinkStyle())
                .disabled(diary.book.cycles.isEmpty)
                .opacity(diary.book.cycles.isEmpty ? 0.5 : 1)
                RowLine(inset: 40)
                Button { navigator.sheet = .care } label: { SettingRow(symbol: "leaf", title: "Routines and reads", note: "With Posy") }.buttonStyle(SinkStyle())
            }
        }
        .sheet(item: $report) { ShareSheet(text: $0.text).presentationDetents([.medium, .large]) }
    }

    private var flowers: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: textSize.isAccessibilitySize ? 1 : 2), spacing: Theme.Spacing.sm) {
            ForEach(Array(pressed.enumerated()), id: \.element.id) { index, cycle in
                Button { navigator.sheet = .cycle(cycle) } label: { PressedCard(cycle: cycle, petals: diary.petals(of: cycle), tilt: FlowerDrawing.noise(cycle.start.number) * 24 - 12) }
                    .buttonStyle(SinkStyle())
                    .modifier(LaidDown(order: index))
            }
        }
    }

    private var empty: some View {
        Card(spacing: Theme.Spacing.sm) {
            FlowerDrawing(petals: diary.petals(), palette: .pressed, open: 40, isPressed: true)
                .frame(height: 150).frame(maxWidth: .infinity).opacity(0.22)
            CardTitle("No flower yet")
            Text("When your next period starts, this cycle is pressed and kept here, with one petal for each of its days.")
                .font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
        }
    }

    @ViewBuilder private var oftenCard: some View {
        let often = diary.oftenSymptoms(since: diary.today - 89).prefix(5)
        if !often.isEmpty {
            Card(spacing: Theme.Spacing.sm) {
                CardTitle("Often in the last 90 days")
                ForEach(often, id: \.symptom.id) { item in
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: item.symptom.symbol).foregroundStyle(Theme.accentInk).frame(width: 26).accessibilityHidden(true)
                        Text(item.symptom.title).frame(maxWidth: .infinity, alignment: .leading)
                        Text(item.days.days).foregroundStyle(Theme.secondary)
                    }
                    .font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}

/// A page is laid down on the table, one after another, the first time it comes into view.
private struct LaidDown: ViewModifier {
    let order: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDown = false

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isDown || reduceMotion ? 0 : 7), anchor: .bottomLeading)
            .offset(y: isDown || reduceMotion ? 0 : 60)
            .opacity(isDown || reduceMotion ? 1 : 0)
            .onAppear { withAnimation(.spring(duration: 0.6, bounce: 0.18).delay(Double(min(order, 5)) * 0.07 + 0.1)) { isDown = true } }
    }
}
