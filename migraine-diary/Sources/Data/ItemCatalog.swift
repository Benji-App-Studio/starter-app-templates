import Foundation
import SwiftData

/// The built-in lists. Medication uses generic names only and never suggests a dose; the region
/// picked in onboarding only changes what the common pain reliever is called.
enum ItemCatalog {
    static func entries(for kind: ItemKind, region: Region) -> [CatalogEntry] {
        switch kind {
        case .symptom: symptoms
        case .trigger: triggers
        case .medication: medications(region: region)
        case .relief: reliefs
        }
    }

    /// The illustration for a built-in item, or nil for one the person added (it keeps its symbol).
    static func art(for uid: String) -> String? {
        artUIDs.contains(uid) ? "item-" + uid.replacingOccurrences(of: ".", with: "-") : nil
    }

    private static let artUIDs: Set<String> = {
        var all = symptoms + triggers + reliefs
        for region in Region.allCases { all += medications(region: region) }
        return Set(all.map(\.uid))
    }()

    static let symptoms: [CatalogEntry] = [
        CatalogEntry(uid: "sym.light", name: "Light bothers me", symbol: "sun.max"),
        CatalogEntry(uid: "sym.sound", name: "Sound bothers me", symbol: "speaker.wave.3"),
        CatalogEntry(uid: "sym.smell", name: "Smells bother me", symbol: "nose"),
        CatalogEntry(uid: "sym.nausea", name: "Nausea", symbol: "face.dashed"),
        CatalogEntry(uid: "sym.dizzy", name: "Dizziness", symbol: "tornado"),
        CatalogEntry(uid: "sym.vision", name: "Visual changes", symbol: "eye"),
        CatalogEntry(uid: "sym.neck", name: "Stiff neck", symbol: "figure.stand"),
        CatalogEntry(uid: "sym.tired", name: "Tiredness", symbol: "zzz"),
        CatalogEntry(uid: "sym.focus", name: "Hard to focus", symbol: "brain.head.profile"),
        CatalogEntry(uid: "sym.tingle", name: "Tingling", symbol: "hand.raised"),
        CatalogEntry(uid: "sym.mood", name: "Low mood", symbol: "cloud.rain"),
        CatalogEntry(uid: "sym.yawn", name: "Yawning", symbol: "moon.zzz"),
    ]

    static let triggers: [CatalogEntry] = [
        CatalogEntry(uid: "trg.stress", name: "Stress", symbol: "bolt.heart"),
        CatalogEntry(uid: "trg.lesssleep", name: "Too little sleep", symbol: "moon.zzz"),
        CatalogEntry(uid: "trg.moresleep", name: "Slept in", symbol: "bed.double"),
        CatalogEntry(uid: "trg.meal", name: "Skipped a meal", symbol: "fork.knife"),
        CatalogEntry(uid: "trg.water", name: "Not enough water", symbol: "drop.halffull"),
        CatalogEntry(uid: "trg.alcohol", name: "Alcohol", symbol: "wineglass"),
        CatalogEntry(uid: "trg.caffeine", name: "Caffeine", symbol: "cup.and.saucer"),
        CatalogEntry(uid: "trg.screen", name: "Screen time", symbol: "iphone"),
        CatalogEntry(uid: "trg.light", name: "Bright light", symbol: "sun.max"),
        CatalogEntry(uid: "trg.noise", name: "Loud noise", symbol: "speaker.wave.3"),
        CatalogEntry(uid: "trg.smell", name: "Strong smell", symbol: "nose"),
        CatalogEntry(uid: "trg.weather", name: "Weather change", symbol: "cloud.sun"),
        CatalogEntry(uid: "trg.travel", name: "Travel", symbol: "airplane"),
        CatalogEntry(uid: "trg.exercise", name: "Hard exercise", symbol: "figure.run"),
        CatalogEntry(uid: "trg.cycle", name: "Menstrual cycle", symbol: "calendar"),
    ]

    static func medications(region: Region) -> [CatalogEntry] {
        var list = [
            CatalogEntry(uid: "med.ibuprofen", name: "Ibuprofen", symbol: "pills"),
            CatalogEntry(uid: "med.paracetamol", name: region.painRelieverName, symbol: "pills"),
            CatalogEntry(uid: "med.aspirin", name: "Aspirin", symbol: "pills"),
            CatalogEntry(uid: "med.naproxen", name: "Naproxen", symbol: "pills"),
            CatalogEntry(uid: "med.triptan", name: "Triptan", symbol: "pills"),
            CatalogEntry(uid: "med.antinausea", name: "Anti-nausea medicine", symbol: "cross.vial"),
            CatalogEntry(uid: "med.preventive", name: "Preventive medicine", symbol: "calendar.badge.clock"),
        ]
        if region == .japan {
            list.insert(CatalogEntry(uid: "med.loxoprofen", name: "Loxoprofen", symbol: "pills"), at: 2)
        }
        return list
    }

    static let reliefs: [CatalogEntry] = [
        CatalogEntry(uid: "rel.dark", name: "Rest in a dark room", symbol: "moon"),
        CatalogEntry(uid: "rel.sleep", name: "Sleep", symbol: "bed.double"),
        CatalogEntry(uid: "rel.cold", name: "Cold pack", symbol: "snowflake"),
        CatalogEntry(uid: "rel.warm", name: "Warm compress", symbol: "flame"),
        CatalogEntry(uid: "rel.water", name: "Drink water", symbol: "drop"),
        CatalogEntry(uid: "rel.eat", name: "Eat something", symbol: "fork.knife"),
        CatalogEntry(uid: "rel.air", name: "Fresh air", symbol: "wind"),
        CatalogEntry(uid: "rel.quiet", name: "Quiet", symbol: "speaker.slash"),
        CatalogEntry(uid: "rel.massage", name: "Massage", symbol: "hand.raised"),
        CatalogEntry(uid: "rel.breathe", name: "Slow breathing", symbol: "lungs"),
        CatalogEntry(uid: "rel.shower", name: "Shower", symbol: "shower"),
    ]

    /// Copies the built-in lists into SwiftData the first time, or after the data is deleted.
    static func seedIfNeeded(in context: ModelContext, region: Region) {
        let count = (try? context.fetchCount(FetchDescriptor<DiaryItem>())) ?? 0
        guard count == 0 else { return }
        for kind in ItemKind.allCases {
            for (index, entry) in entries(for: kind, region: region).enumerated() {
                context.insert(DiaryItem(uid: entry.uid, kind: kind, name: entry.name, symbol: entry.symbol, order: index))
            }
        }
        try? context.save()
    }

    /// Renames the common pain reliever when the region changes, unless the person renamed it.
    static func applyRegion(_ region: Region, in context: ModelContext) {
        let uid = "med.paracetamol"
        let descriptor = FetchDescriptor<DiaryItem>(predicate: #Predicate { $0.uid == uid })
        if let item = try? context.fetch(descriptor).first,
           Region.allCases.map(\.painRelieverName).contains(item.name) {
            item.name = region.painRelieverName
        }
        if region == .japan {
            let japanese = "med.loxoprofen"
            let existing = (try? context.fetchCount(FetchDescriptor<DiaryItem>(predicate: #Predicate { $0.uid == japanese }))) ?? 0
            if existing == 0 {
                context.insert(DiaryItem(uid: japanese, kind: .medication, name: "Loxoprofen", symbol: "pills", order: 2))
            }
        }
        try? context.save()
    }
}
