import Foundation

/// The two text tabs on My Work.
enum WorksFilter: String, CaseIterable, Identifiable {
    case all, finished

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All Work"
        case .finished: "Finished"
        }
    }
}
