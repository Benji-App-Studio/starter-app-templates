import SwiftData
import SwiftUI

/// Add a weight. Below it the last ones, which can be deleted.
struct WeightEditor: View {
    @Environment(AppModel.self) private var model
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @State private var kilograms = 70.0
    @State private var date = Date.now
    @State private var deleted: (date: Date, kilograms: Double)?

    private var metric: Bool { model.profile.usesMetric }

    var body: some View {
        SheetPage(title: "Add a weight") {
            Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                MeasureDial(kind: .weight, metric: metric, value: $kilograms)
                RowLine()
                DatePicker("When", selection: $date, in: ...Date.now).font(Theme.Typeface.strong).foregroundStyle(Theme.ink).frame(minHeight: Theme.Size.hit)
            }
            if !weights.isEmpty {
                RowCard(title: "Last ones") {
                    ForEach(Array(weights.prefix(8).enumerated()), id: \.element.persistentModelID) { index, entry in
                        if index > 0 { RowLine() }
                        HStack {
                            Text(FastFormat.day(entry.date, now: clock.now)).foregroundStyle(Theme.ink)
                            Spacer()
                            Text(Units.weight(entry.kilograms, metric: metric)).foregroundStyle(Theme.secondary)
                            Button { delete(entry) } label: { Image(systemName: "trash").foregroundStyle(Theme.danger).frame(width: Theme.Size.hit, height: Theme.Size.hit).contentShape(.rect) }
                                .buttonStyle(SinkStyle())
                                .accessibilityLabel("Delete")
                        }
                        .font(Theme.Typeface.strong)
                        .frame(minHeight: Theme.Size.row - 6)
                    }
                    if let deleted {
                        RowLine()
                        QuietButton(title: "Undo: \(Units.weight(deleted.kilograms, metric: metric)) was deleted") {
                            context.insert(WeightEntry(date: deleted.date, kilograms: deleted.kilograms))
                            self.deleted = nil
                            save()
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .animation(Motion.quick, value: weights.count)
            }
        } foot: {
            MainButton(title: "Save") {
                context.insert(WeightEntry(date: date, kilograms: kilograms))
                if save() { dismiss() }
            }
        }
        .tint(Theme.accentInk)
        .onAppear { kilograms = weights.first?.kilograms ?? model.profile.startWeightKg ?? 70 }
    }

    private func delete(_ entry: WeightEntry) {
        deleted = (entry.date, entry.kilograms)
        context.delete(entry)
        save()
    }

    @discardableResult
    private func save() -> Bool {
        do { try context.save(); return true } catch { context.rollback(); return false }
    }
}
