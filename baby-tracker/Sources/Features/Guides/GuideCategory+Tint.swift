import SwiftUI

extension GuideCategory {
    /// The soft wash behind a guide's tag and its table of contents bar.
    var tint: Color {
        switch self {
        case .feeding: Theme.Tint.feed
        case .sleep: Theme.Tint.sleep
        case .recovery: Theme.Tint.health
        }
    }
}
