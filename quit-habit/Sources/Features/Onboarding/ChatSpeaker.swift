import SwiftUI

/// The two guides and the colour of their name tag.
enum ChatSpeaker: Hashable {
    case nimbus, pip

    var name: String {
        switch self {
        case .nimbus: "Nimbus"
        case .pip: "Pip"
        }
    }

    var tag: Color {
        switch self {
        case .nimbus: Theme.accent
        case .pip: Theme.sun
        }
    }

    var onTag: Color {
        switch self {
        case .nimbus: Theme.onAccent
        case .pip: Theme.onSun
        }
    }
}
