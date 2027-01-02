import Foundation
import HealthKit

/// Optional: writes finished sessions to Apple Health as mindful minutes.
/// Only asked for when the person turns it on in Settings; the app works fully without it.
enum MindfulMinutes {
    private static let store = HKHealthStore()

    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private static var type: HKCategoryType { HKCategoryType(.mindfulSession) }

    /// Shows the Health sheet. Returns true when the sheet was handled.
    static func requestAccess() async -> Bool {
        guard isAvailable else { return false }
        do {
            try await store.requestAuthorization(toShare: [type], read: [])
            return true
        } catch {
            return false
        }
    }

    /// Health reports write access (only read access is hidden), so a "Don't Allow" shows here.
    static var canSave: Bool {
        isAvailable && store.authorizationStatus(for: type) == .sharingAuthorized
    }

    static func save(start: Date, end: Date) async {
        guard canSave else { return }
        let sample = HKCategorySample(type: type, value: HKCategoryValue.notApplicable.rawValue, start: start, end: end)
        try? await store.save(sample)
    }
}
