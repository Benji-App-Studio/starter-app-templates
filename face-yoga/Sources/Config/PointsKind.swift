import Foundation

/// Why points were earned. The raw value is stored with each event.
nonisolated enum PointsKind: String, CaseIterable, Sendable {
    case workout, diary, reminder, checkIn, selfie

    var points: Int {
        switch self {
        case .workout: 1
        case .diary: 1
        case .reminder: 5
        case .checkIn: 1
        case .selfie: 2
        }
    }

    var title: String {
        switch self {
        case .workout: "Finished a routine"
        case .diary: "Logged the skin diary"
        case .reminder: "Set a training reminder"
        case .checkIn: "Daily check-in"
        case .selfie: "Took a progress photo"
        }
    }

    var symbol: String {
        switch self {
        case .workout: "figure.mind.and.body"
        case .diary: "book.closed"
        case .reminder: "bell"
        case .checkIn: "checkmark.circle"
        case .selfie: "camera"
        }
    }
}
