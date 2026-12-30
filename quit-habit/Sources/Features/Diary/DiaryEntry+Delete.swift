import SwiftData

extension DiaryEntry {
    /// Trophies stay once won, and the first day is not an entry.
    var isDeletable: Bool {
        switch source {
        case .trophy, .firstDay: false
        default: true
        }
    }

    func delete(in context: ModelContext) {
        switch source {
        case .checkIn(let row): context.delete(row)
        case .craving(let row): context.delete(row)
        case .slip(let row): context.delete(row)
        case .memory(let row): context.delete(row)
        case .challenge(let row): context.delete(row)
        case .breath(let row): context.delete(row)
        case .post(let row): context.delete(row)
        case .trophy, .firstDay: return
        }
        try? context.save()
    }
}
