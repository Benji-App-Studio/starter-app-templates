import SwiftUI

/// The chosen day: its date and cycle day, what is predicted, what is logged, and a button into the
/// day editor.
struct DaySummaryCard: View {
    let day: Date
    let info: DayInfo
    let log: DayLog?
    let showsFertility: Bool
    let onEdit: () -> Void

    private var isFuture: Bool { day > DayKey.of(.now) }

    private var items: [String] {
        guard let log else { return [] }
        var items: [String] = []
        if log.flow > 0 { items.append("\(CycleConfig.title(of: String(log.flow), in: CycleConfig.flows)) flow") }
        items += log.symptoms.compactMap { CycleConfig.symptom($0.id)?.title }
        items += log.moods.map { CycleConfig.title(of: $0, in: CycleConfig.moods) }
        items += log.sexLife.map { CycleConfig.title(of: $0, in: CycleConfig.sexLife) }
        if log.waterGlasses > 0 { items.append("\(log.waterGlasses) glasses of water") }
        if let weight = log.weightKg { items.append(weight.formatted(.number.precision(.fractionLength(0...1))) + " kg") }
        if let temperature = log.temperatureC { items.append(temperature.formatted(.number.precision(.fractionLength(1))) + " °C") }
        items += log.workouts.compactMap { RoutineLibrary.routine($0)?.title }
        return items
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                if let cycleDay = info.cycleDay {
                    Text("Cycle day \(cycleDay)")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.violet)
                }
            }
            if let line = statusLine {
                Label(line.text, systemImage: line.symbol)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(line.color)
            }
            if !items.isEmpty {
                FlowLayout {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                            .font(Theme.Typeface.caption.weight(.medium))
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(Theme.well, in: .capsule)
                    }
                }
            }
            if let note = log?.note, !note.isEmpty {
                Text(note)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(3)
            }
            if !isFuture {
                Button(action: onEdit) {
                    Label(items.isEmpty ? "Add symptoms and notes" : "Edit this day", systemImage: items.isEmpty ? "plus" : "pencil")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onViolet)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .background(Theme.violet, in: .capsule)
                }
                .buttonStyle(PressStyle())
            }
        }
        .card()
    }

    private var statusLine: (text: String, symbol: String, color: Color)? {
        if info.isLoggedPeriod { return ("Period", "drop.fill", Theme.Phase.period) }
        if info.isPredictedPeriod { return ("Period expected", "drop", Theme.Phase.period) }
        guard showsFertility else { return nil }
        if info.isOvulation { return ("Ovulation: high chance of pregnancy", "sparkle", Theme.Phase.ovulation) }
        if info.isFertile { return ("Fertile window: \(info.chance.title.lowercased())", "leaf.fill", Theme.Phase.ovulation) }
        return nil
    }
}
