import Foundation
import HealthKit

/// Optional: writes finished sessions to Apple Health as mindful minutes.
/// Only asked for when the person turns it on in Profile; the app works fully without it.
enum MindfulMinutes {
    private static let store = HKHealthStore()

    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private static var type: HKCategoryType { HKCategoryType(.mindfulSession) }

    /// Shows the Health sheet. Returns true when the sheet was handled (Health never says whether
    /// writing was allowed until a save is tried).
    static func requestAccess() async -> Bool {
        guard isAvailable else { return false }
        do {
            try await store.requestAuthorization(toShare: [type], read: [])
            return true
        } catch {
            return false
        }
    }

    static func save(start: Date, end: Date) async {
        guard isAvailable, store.authorizationStatus(for: type) == .sharingAuthorized else { return }
        let sample = HKCategorySample(type: type, value: HKCategoryValue.notApplicable.rawValue, start: start, end: end)
        try? await store.save(sample)
    }
}
