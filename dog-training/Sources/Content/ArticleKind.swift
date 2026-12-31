import Foundation

nonisolated enum ArticleKind: String, Codable, Hashable, Sendable {
    case hygiene, relaxation
}

extension ArticleKind {
    var title: String {
        switch self {
        case .hygiene: "Hygiene"
        case .relaxation: "Relaxation"
        }
    }
}
