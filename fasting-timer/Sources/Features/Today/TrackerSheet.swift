import Foundation

enum TrackerSheet: String, Identifiable {
    case water, steps, weight

    var id: String { rawValue }
}
