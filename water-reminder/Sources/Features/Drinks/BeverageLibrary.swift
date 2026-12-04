import Foundation
import SwiftData

/// Seeds the beverage list on first launch and creates custom drinks.
enum BeverageLibrary {
    /// Inserts any catalogue drink that is not in the store yet. Safe to call at every launch.
    static func seedIfNeeded(context: ModelContext) {
        let existing = Set(((try? context.fetch(FetchDescriptor<Beverage>())) ?? []).map(\.id))
        let start = existing.count
        var added = 0
        for (index, seed) in BeverageCatalog.seeds.enumerated() where !existing.contains(seed.id) {
            context.insert(Beverage(
                id: seed.id, name: seed.name, sizeMl: seed.sizeMl, hydration: seed.hydration,
                caffeineMg: seed.caffeineMg, sugary: seed.sugary, alcohol: seed.alcohol, cup: seed.cup,
                colorHex: seed.color, enabled: seed.enabled, order: start == 0 ? index : start + added,
                free: seed.free, isCustom: false
            ))
            added += 1
        }
        if added > 0 { try? context.save() }
    }

    static func water(context: ModelContext) -> Beverage? {
        let id = BeverageCatalog.waterID
        return try? context.fetch(FetchDescriptor<Beverage>(predicate: #Predicate { $0.id == id })).first
    }

    /// Puts every drink back to the catalogue: used by "Reset app".
    static func reset(context: ModelContext) {
        for beverage in (try? context.fetch(FetchDescriptor<Beverage>())) ?? [] {
            context.delete(beverage)
        }
        try? context.save()
        seedIfNeeded(context: context)
    }
}
