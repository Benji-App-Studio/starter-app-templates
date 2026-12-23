import Foundation

/// How a record's parts read in the summary, the list and the report.
enum RecordText {
    static func time(start: Date, end: Date?) -> String {
        let startText = start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute())
        guard let end else { return "\(startText), still going" }
        return "\(startText), lasted \(DurationText.short(end.timeIntervalSince(start)))"
    }

    static func pain(_ level: Int?) -> String {
        guard let level else { return "Not recorded" }
        return "\(level) of 10, \(PainWords.label(level).lowercased())"
    }

    static func zones(_ zones: [PainZone]) -> String {
        zones.isEmpty ? "Not recorded" : zones.map(\.title).joined(separator: ", ")
    }

    static func items(_ items: [ItemRef], none: Bool, kind: ItemKind) -> String {
        if none { return kind.exclusiveTitle }
        return items.isEmpty ? "Not recorded" : items.map(\.name).joined(separator: ", ")
    }

    static func medications(_ meds: [MedTaken], none: Bool) -> String {
        if none { return ItemKind.medication.exclusiveTitle }
        guard !meds.isEmpty else { return "Not recorded" }
        return meds.map { med in
            var text = "\(med.item.name) ×\(med.amountText) at \(med.takenAt.formatted(date: .omitted, time: .shortened))"
            if med.rating != .notRated { text += " (\(med.rating.title.lowercased()))" }
            return text
        }.joined(separator: "\n")
    }

    static func reliefs(_ reliefs: [ReliefTried], none: Bool) -> String {
        if none { return ItemKind.relief.exclusiveTitle }
        guard !reliefs.isEmpty else { return "Not recorded" }
        return reliefs.map { relief in
            relief.rating == .notRated ? relief.item.name : "\(relief.item.name) (\(relief.rating.title.lowercased()))"
        }.joined(separator: ", ")
    }
}
