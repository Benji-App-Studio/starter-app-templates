import Charts
import SwiftData
import SwiftUI

/// Start, current and goal; add a weigh-in; the chart with a dashed goal line; the saved entries.
struct WeightSection: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \WeightEntry.date) private var entries: [WeightEntry]
    @State private var showsEntry = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let answers = model.answers
        let start = answers.weightKg
        let current = entries.last?.kg ?? answers.weightKg
        VStack(spacing: Theme.Spacing.md) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
                                                      : AnyLayout(HStackLayout())
            layout {
                stat("Start weight", start)
                stat("Current weight", current)
                stat("Goal weight", answers.targetKg ?? answers.weightKg)
            }
            .padding(.vertical, Theme.Spacing.sm)
            Button("Add a weight entry", systemImage: "plus") { showsEntry = true }
                .buttonStyle(.primary)
            if !entries.isEmpty {
                Text("Weight")
                    .font(Theme.Typeface.displaySmall)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, Theme.Spacing.sm)
                Chart {
                    ForEach(entries) { entry in
                        LineMark(x: .value("Date", entry.date), y: .value("Weight", entry.kg))
                            .foregroundStyle(Theme.leaf)
                        PointMark(x: .value("Date", entry.date), y: .value("Weight", entry.kg))
                            .foregroundStyle(Theme.leaf)
                            .symbolSize(80)
                    }
                    if let target = answers.targetKg {
                        RuleMark(y: .value("Goal", target))
                            .foregroundStyle(Theme.muted)
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .annotation(position: .top, alignment: .leading) {
                                Text(answers.weightText(target))
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.muted)
                            }
                    }
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .frame(height: 200)
                .padding(Theme.Spacing.md)
                .outlinedCard()
            }
            VStack(alignment: .leading, spacing: 0) {
                Text("Weights saved")
                    .font(Theme.Typeface.displaySmall)
                    .foregroundStyle(Theme.ink)
                    .padding(.bottom, Theme.Spacing.xs)
                if entries.isEmpty {
                    Text("Your weigh-ins appear here.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                ForEach(entries.reversed()) { entry in
                    HStack {
                        Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                            .foregroundStyle(Theme.body)
                        Spacer()
                        Text(answers.weightText(entry.kg))
                            .foregroundStyle(Theme.ink)
                            .fontWeight(.semibold)
                        IconButton(title: "Delete weigh-in", systemImage: "trash") { context.delete(entry) }
                            .foregroundStyle(Theme.over)
                    }
                    .font(Theme.Typeface.body)
                    Divider()
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .sensoryFeedback(.success, trigger: entries.count) { old, new in new > old }
        .sheet(isPresented: $showsEntry) {
            WeightEntrySheet(imperial: answers.imperial, initial: current ?? 70)
        }
    }

    private func stat(_ title: String, _ kg: Double?) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(kg.map(model.answers.weightText) ?? "–")
                .font(Theme.Typeface.lead.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(title)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
