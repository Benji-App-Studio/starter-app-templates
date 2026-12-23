import SwiftUI

extension CourseKind {
    /// The card colour for each kind of course.
    var fill: Color {
        switch self {
        case .basics: Theme.accentSoft
        case .troubleshooting: Theme.caramelSoft
        case .program: Theme.mintSoft
        case .game: Theme.sky
        }
    }
}
