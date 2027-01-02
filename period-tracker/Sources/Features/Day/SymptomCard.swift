import SwiftUI

/// Symptoms as chips. A chosen one gets a line on which its strength is set.
struct SymptomCard: View {
    let log: DayLog?
    /// Shown before "More" is tapped.
    let often: [String]
    @Binding var showsAll: Bool
    let onLevel: (String, Int) -> Void

    private var chosen: [LoggedSymptom] { log?.symptoms ?? [] }

    var body: some View {
        Card(spacing: Theme.Spacing.sm) {
            CardTitle("Body")
            if showsAll {
                ForEach(CycleConfig.symptomGroups) { group in
                    Text(group.title).font(Theme.Typeface.note.weight(.semibold)).foregroundStyle(Theme.secondary)
                    chips(group.symptoms)
                }
            } else {
                // What is written stands there too.
                chips((often + chosen.map(\.id).filter { !often.contains($0) }).compactMap(CycleConfig.symptom))
            }
            QuietButton(title: showsAll ? "Show less" : "More symptoms") { withAnimation(Motion.slide) { showsAll.toggle() } }.padding(.leading, -Theme.Spacing.md)
            if !chosen.isEmpty {
                VStack(spacing: 0) {
                    ForEach(chosen, id: \.id) { item in
                        RowLine()
                        StrengthRow(title: CycleConfig.symptom(item.id)?.title ?? item.id, level: item.level) { onLevel(item.id, $0) }
                    }
                }
            }
        }
        .animation(Motion.slide, value: chosen)
    }

    private func chips(_ symptoms: [Symptom]) -> some View {
        FlowLayout(spacing: Theme.Spacing.xs) {
            ForEach(symptoms) { symptom in
                let isOn = (log?.level(of: symptom.id) ?? 0) > 0
                ChoiceChip(title: symptom.title, symbol: symptom.symbol, isOn: isOn) { onLevel(symptom.id, isOn ? 0 : 2) }
            }
        }
    }
}

/// How strong it was, as one to four petals.
private struct StrengthRow: View {
    let title: String
    let level: Int
    let onChange: (Int) -> Void
    private static let words = ["a little", "medium", "strong", "very strong"]

    var body: some View {
        FormRow(title: title) {
            HStack(spacing: 0) {
                ForEach(1...4, id: \.self) { step in
                    Button { onChange(step) } label: {
                        LittlePetal(size: 22).fill(step <= level ? Theme.rose : Theme.well).frame(width: 22, height: 26)
                            .scaleEffect(step <= level ? 1 : 0.82, anchor: .bottom)
                            .frame(width: 38, height: Theme.Size.hit).contentShape(.rect)
                    }
                    .buttonStyle(SinkStyle())
                }
            }
            .padding(.leading, 6)
            .padding(.trailing, -8)
        }
        .font(Theme.Typeface.body)
        .foregroundStyle(Theme.ink)
        .sensoryFeedback(.selection, trigger: level)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(Self.words[min(3, max(0, level - 1))])
        .accessibilityAdjustableAction { onChange(min(4, max(1, level + ($0 == .increment ? 1 : -1)))) }
    }
}

/// One petal that stands on its point.
nonisolated struct LittlePetal: Shape {
    let size: CGFloat
    func path(in box: CGRect) -> Path {
        FlowerDrawing.petal(length: box.height, width: box.width * 0.86, isRound: true, skew: 0).offsetBy(dx: box.midX, dy: box.maxY)
    }
}
