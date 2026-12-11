import Foundation
import SwiftData

/// About ten weeks of believable records for screenshots and QA, the same every time. Debug builds
/// only offer it.
enum SampleData {
    private struct Day {
        let daysAgo: Int
        let hour: Int
        let hours: Double
        let pain: Int
        let zones: [PainZone]
        let symptoms: [String]
        let triggers: [String]
        let meds: [(String, Double, ReliefRating)]
        let reliefs: [(String, ReliefRating)]
        let note: String
    }

    private static let days: [Day] = [
        Day(daysAgo: 68, hour: 7, hours: 9, pain: 7, zones: [.templeLeft, .eyeLeft], symptoms: ["sym.light", "sym.nausea"],
            triggers: ["trg.lesssleep", "trg.stress"], meds: [("med.ibuprofen", 1, .somewhat)], reliefs: [("rel.dark", .helped)], note: ""),
        Day(daysAgo: 61, hour: 16, hours: 4, pain: 5, zones: [.foreheadLeft, .foreheadRight], symptoms: ["sym.light"],
            triggers: ["trg.screen", "trg.water"], meds: [], reliefs: [("rel.water", .somewhat), ("rel.air", .helped)], note: "Long day at the desk."),
        Day(daysAgo: 55, hour: 6, hours: 14, pain: 8, zones: [.templeLeft, .backLeft], symptoms: ["sym.light", "sym.sound", "sym.nausea"],
            triggers: ["trg.lesssleep", "trg.alcohol"], meds: [("med.triptan", 1, .helped), ("med.antinausea", 1, .somewhat)],
            reliefs: [("rel.dark", .helped), ("rel.sleep", .helped)], note: "Woke up with it."),
        Day(daysAgo: 49, hour: 13, hours: 3, pain: 4, zones: [.foreheadRight, .templeRight], symptoms: ["sym.focus"],
            triggers: ["trg.meal"], meds: [("med.paracetamol", 1, .somewhat)], reliefs: [("rel.eat", .helped)], note: ""),
        Day(daysAgo: 44, hour: 8, hours: 11, pain: 7, zones: [.templeLeft, .eyeLeft], symptoms: ["sym.light", "sym.nausea", "sym.yawn"],
            triggers: ["trg.stress", "trg.weather"], meds: [("med.triptan", 1, .helped)], reliefs: [("rel.cold", .somewhat)], note: ""),
        Day(daysAgo: 38, hour: 18, hours: 5, pain: 6, zones: [.baseLeft, .backLeft], symptoms: ["sym.neck", "sym.tired"],
            triggers: ["trg.screen", "trg.lesssleep"], meds: [("med.ibuprofen", 1, .didntHelp)], reliefs: [("rel.massage", .somewhat)], note: ""),
        Day(daysAgo: 33, hour: 9, hours: 2.5, pain: 3, zones: [.foreheadLeft, .foreheadRight], symptoms: [],
            triggers: ["trg.caffeine"], meds: [], reliefs: [("rel.water", .helped)], note: "Missed my morning coffee."),
        Day(daysAgo: 27, hour: 7, hours: 16, pain: 9, zones: [.templeLeft, .eyeLeft, .crown], symptoms: ["sym.light", "sym.sound", "sym.nausea", "sym.vision"],
            triggers: ["trg.lesssleep", "trg.stress", "trg.meal"], meds: [("med.triptan", 1, .somewhat), ("med.antinausea", 1, .helped)],
            reliefs: [("rel.dark", .helped), ("rel.quiet", .helped)], note: "Worst one this year. Ask about it at the next visit."),
        Day(daysAgo: 21, hour: 15, hours: 4, pain: 5, zones: [.templeRight], symptoms: ["sym.light"],
            triggers: ["trg.light", "trg.water"], meds: [("med.ibuprofen", 1, .helped)], reliefs: [], note: ""),
        Day(daysAgo: 16, hour: 6, hours: 10, pain: 7, zones: [.templeLeft, .eyeLeft], symptoms: ["sym.light", "sym.nausea"],
            triggers: ["trg.alcohol", "trg.lesssleep"], meds: [("med.triptan", 1, .helped)], reliefs: [("rel.sleep", .helped)], note: ""),
        Day(daysAgo: 11, hour: 12, hours: 3, pain: 4, zones: [.foreheadLeft, .foreheadRight], symptoms: ["sym.focus"],
            triggers: ["trg.screen"], meds: [], reliefs: [("rel.air", .helped), ("rel.breathe", .somewhat)], note: ""),
        Day(daysAgo: 6, hour: 8, hours: 8, pain: 6, zones: [.templeLeft], symptoms: ["sym.light", "sym.yawn"],
            triggers: ["trg.stress", "trg.weather"], meds: [("med.paracetamol", 1, .somewhat)], reliefs: [("rel.dark", .helped)], note: ""),
        Day(daysAgo: 2, hour: 17, hours: 5, pain: 5, zones: [.baseRight, .backRight], symptoms: ["sym.neck"],
            triggers: ["trg.screen", "trg.exercise"], meds: [("med.ibuprofen", 1, .helped)], reliefs: [("rel.warm", .helped)], note: ""),
    ]

    /// How many records `load` writes.
    static var recordCount: Int { days.count }

    static func load(into context: ModelContext, region: Region) {
        DataReset.deleteAll(in: context)
        ItemCatalog.seedIfNeeded(in: context, region: region)
        let catalog = Dictionary(uniqueKeysWithValues: ItemKind.allCases
            .flatMap { ItemCatalog.entries(for: $0, region: region) }
            .map { ($0.uid, ItemRef(uid: $0.uid, name: $0.name, symbol: $0.symbol)) })
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        for day in days {
            guard let date = calendar.date(byAdding: .day, value: -day.daysAgo, to: today),
                  let start = calendar.date(bySettingHour: day.hour, minute: 15, second: 0, of: date) else { continue }
            let end = start.addingTimeInterval(day.hours * 3600)
            let meds = day.meds.compactMap { uid, amount, rating in
                catalog[uid].map { MedTaken(item: $0, amount: amount, takenAt: start.addingTimeInterval(1800), rating: rating) }
            }
            let reliefs = day.reliefs.compactMap { uid, rating in catalog[uid].map { ReliefTried(item: $0, rating: rating) } }
            var none: [String] = []
            if meds.isEmpty { none.append(ItemKind.medication.rawValue) }
            if day.symptoms.isEmpty { none.append(ItemKind.symptom.rawValue) }
            context.insert(Attack(start: start, end: min(end, .now), pain: day.pain, painZones: day.zones.map(\.rawValue),
                                  symptoms: day.symptoms.compactMap { catalog[$0] },
                                  triggers: day.triggers.compactMap { catalog[$0] },
                                  medications: meds, reliefs: reliefs, answeredNone: none, notes: day.note,
                                  createdAt: start))
        }
        try? context.save()
    }
}
