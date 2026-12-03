import Foundation

/// A built-in activity and its MET value, for a rough calories-burned estimate.
struct Activity: Identifiable, Hashable {
    let id: String
    let name: String
    let systemImage: String
    let met: Double

    /// kcal ≈ MET × kg × hours.
    func calories(minutes: Int, weightKg: Double) -> Int {
        Int((met * weightKg * Double(minutes) / 60).rounded())
    }

    static let all: [Activity] = [
        Activity(id: "walking", name: "Walking", systemImage: "figure.walk", met: 3.5),
        Activity(id: "running", name: "Running", systemImage: "figure.run", met: 9.8),
        Activity(id: "cycling", name: "Cycling", systemImage: "figure.outdoor.cycle", met: 7.5),
        Activity(id: "swimming", name: "Swimming", systemImage: "figure.pool.swim", met: 6),
        Activity(id: "hiking", name: "Hiking", systemImage: "figure.hiking", met: 6),
        Activity(id: "yoga", name: "Yoga", systemImage: "figure.yoga", met: 2.5),
        Activity(id: "strength", name: "Strength training", systemImage: "dumbbell", met: 5),
        Activity(id: "dancing", name: "Dancing", systemImage: "figure.dance", met: 5),
        Activity(id: "pilates", name: "Pilates", systemImage: "figure.pilates", met: 3),
        Activity(id: "tennis", name: "Tennis", systemImage: "figure.tennis", met: 7.3),
    ].sorted { $0.name < $1.name }
}
