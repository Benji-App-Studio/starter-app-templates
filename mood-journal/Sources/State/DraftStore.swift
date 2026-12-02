import Foundation

/// Unsaved check-ins, one per day, kept in UserDefaults so words survive switching tabs, closing the
/// day sheet or the app being quit. Saving, removing the day, erasing everything and resetting the
/// app clear them.
enum DraftStore {
    private static let key = "drafts.checkIns"
    private static var defaults: UserDefaults { .standard }

    static func draft(for day: String) -> CheckInDraft? {
        all()[day]
    }

    static func save(_ draft: CheckInDraft, for day: String) {
        var drafts = all()
        drafts[day] = draft
        write(drafts)
    }

    static func clear(_ day: String) {
        var drafts = all()
        guard drafts.removeValue(forKey: day) != nil else { return }
        write(drafts)
    }

    static func clearAll() {
        defaults.removeObject(forKey: key)
    }

    private static func all() -> [String: CheckInDraft] {
        guard let data = defaults.data(forKey: key) else { return [:] }
        return (try? JSONDecoder().decode([String: CheckInDraft].self, from: data)) ?? [:]
    }

    private static func write(_ drafts: [String: CheckInDraft]) {
        if drafts.isEmpty {
            defaults.removeObject(forKey: key)
        } else if let data = try? JSONEncoder().encode(drafts) {
            defaults.set(data, forKey: key)
        }
    }
}
