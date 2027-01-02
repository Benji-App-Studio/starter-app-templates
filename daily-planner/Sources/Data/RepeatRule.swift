import Foundation

/// How often a task comes back. Anything but `once` is a Pro feature.
enum RepeatRule: String, CaseIterable, Identifiable, Codable, Sendable {
    case once, daily, weekly, monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .once: "Once"
        case .daily: "Every day"
        case .weekly: "Every week"
        case .monthly: "Every month"
        }
    }

    var sentence: String { self == .once ? "Once" : "Comes back \(title.lowercased())" }
}
