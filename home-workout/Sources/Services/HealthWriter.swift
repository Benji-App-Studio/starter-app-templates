import HealthKit

/// Saves finished workouts to Apple Health. Nothing is read. Permission is asked for only when the
/// Apple Health switch is turned on, in Settings or on the onboarding Health step.
final class HealthWriter {
    private let store = HKHealthStore()

    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private var shareTypes: Set<HKSampleType> {
        [HKObjectType.workoutType(), HKQuantityType(.activeEnergyBurned)]
    }

    /// True when the request went through and saving workouts is allowed.
    func requestAccess() async -> Bool {
        guard Self.isAvailable else { return false }
        do {
            try await store.requestAuthorization(toShare: shareTypes, read: [])
        } catch {
            return false
        }
        return store.authorizationStatus(for: HKObjectType.workoutType()) == .sharingAuthorized
    }

    var canSave: Bool {
        Self.isAvailable && store.authorizationStatus(for: HKObjectType.workoutType()) == .sharingAuthorized
    }

    /// Saves one interval workout with its estimated active energy. True when it was saved.
    func save(start: Date, end: Date, calories: Int) async -> Bool {
        guard canSave, end > start else { return false }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .highIntensityIntervalTraining
        configuration.locationType = .indoor
        let builder = HKWorkoutBuilder(healthStore: store, configuration: configuration, device: .local())
        let energy = HKQuantitySample(
            type: HKQuantityType(.activeEnergyBurned),
            quantity: HKQuantity(unit: .kilocalorie(), doubleValue: Double(calories)),
            start: start,
            end: end
        )
        do {
            try await builder.beginCollection(at: start)
            try await builder.addSamples([energy])
            try await builder.endCollection(at: end)
            return try await builder.finishWorkout() != nil
        } catch {
            return false
        }
    }
}
