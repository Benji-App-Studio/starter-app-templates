import Foundation

/// The one-line description of an entry used on cards, the timeline and History.
enum EntrySummary {
    static func title(_ entry: LogEntry) -> String {
        switch entry.kind {
        case .combo: entry.subtype == "bottle" ? "Combo · Bottle" : "Combo · Breastfeed"
        case .routine: entry.subtype.flatMap(BabyRoutine.init)?.title ?? "Routine"
        case .parentRoutine: entry.subtype.flatMap(ParentRoutine.init)?.title ?? "Routine"
        case .first: entry.title.isEmpty ? "Baby first" : entry.title
        case .milestone: MilestonesConfig.all.first { $0.id == entry.milestoneID }?.text ?? "Milestone"
        case .mood: entry.subtype.flatMap(Mood.init)?.title ?? "Mood"
        case .journal: entry.title.isEmpty ? "Journal" : entry.title
        default: entry.kind.title
        }
    }

    static func detail(_ entry: LogEntry, units: Units, now: Date = .now) -> String {
        var parts: [String] = []
        switch entry.kind {
        case .breastfeed:
            parts.append(Format.duration(entry.duration(at: now)))
            let left = entry.seconds(.left, at: now), right = entry.seconds(.right, at: now)
            if left > 0 && right > 0 { parts.append("L \(Format.duration(TimeInterval(left))) · R \(Format.duration(TimeInterval(right)))") }
            if let side = entry.lastSide { parts.append("last side \(side.title.lowercased())") }
        case .bottle:
            if let ml = entry.amountML { parts.append(units.volume.format(ml)) }
            if let milk = entry.subtype.flatMap(MilkKind.init) { parts.append(milk.title.lowercased()) }
        case .combo:
            if entry.subtype == "bottle" {
                if let ml = entry.amountML { parts.append(units.volume.format(ml)) }
            } else {
                parts.append(Format.duration(entry.duration(at: now)))
            }
        case .solids:
            let foods = entry.foods.map(\.name)
            parts.append(foods.isEmpty ? "No foods added" : foods.joined(separator: ", "))
            if let meal = entry.subtype.flatMap(Meal.init) { parts.append(meal.title.lowercased()) }
        case .pump:
            parts.append(Format.duration(entry.duration(at: now)))
            if let total = pumpTotal(entry) { parts.append(units.volume.format(total)) }
        case .diaper:
            let kinds = entry.tags.compactMap(DiaperKind.init).map { $0.title.lowercased() }
            parts.append(kinds.isEmpty ? "change" : kinds.joined(separator: " + "))
            if entry.flagA { parts.append("blowout") }
            if entry.flagB { parts.append("rash") }
        case .sleep, .parentSleep:
            parts.append(entry.isRunning ? "Sleeping · \(Format.duration(entry.duration(at: now)))" : Format.duration(entry.duration(at: now), showSeconds: false))
        case .growth:
            if let kg = entry.weightKg { parts.append(units.body.formatWeight(kg)) }
            if let cm = entry.heightCm { parts.append(units.body.formatLength(cm)) }
            if let head = entry.headCm { parts.append("head \(units.body.formatLength(head))") }
        case .medical, .parentHealth:
            if let c = entry.temperatureC { parts.append(units.temperature.format(c)) }
            parts.append(contentsOf: entry.tags)
            parts.append(contentsOf: entry.medications.map { $0.dose.isEmpty ? $0.name : "\($0.name) \($0.dose)" })
        case .vaccine:
            parts.append(entry.tags.isEmpty ? "No vaccines added" : entry.tags.joined(separator: ", "))
        case .hydration:
            if let ml = entry.amountML { parts.append(units.volume.format(ml)) }
        case .nutrition:
            let foods = entry.foods.map(\.name)
            if let meal = entry.subtype.flatMap(Meal.init) { parts.append(meal.title) }
            if !foods.isEmpty { parts.append(foods.joined(separator: ", ")) }
        case .mood:
            if let level = entry.intensity.flatMap(Intensity.init) { parts.append(level.title.lowercased()) }
        case .routine, .parentRoutine, .first, .journal, .milestone:
            break
        }
        if parts.isEmpty && !entry.notes.isEmpty { parts.append(entry.notes) }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ").sentenceStart
    }

    static func pumpTotal(_ entry: LogEntry) -> Double? {
        if let total = entry.amountML { return total }
        let sum = (entry.leftML ?? 0) + (entry.rightML ?? 0)
        return sum > 0 ? sum : nil
    }
}
