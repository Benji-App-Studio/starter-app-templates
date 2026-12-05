import Foundation

struct GuideSection: Identifiable, Hashable, Sendable {
    var id: String { heading }
    let heading: String
    let body: String
}
