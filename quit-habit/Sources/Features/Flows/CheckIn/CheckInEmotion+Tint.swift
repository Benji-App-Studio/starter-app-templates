import SwiftUI

extension CheckInEmotion {
    /// The colour of the face, for its bar.
    var tint: Color {
        switch self {
        case .anger: Theme.coral
        case .disgust: Theme.olive
        case .enjoyment: Theme.sun
        case .calm: Theme.mint
        case .fear: Theme.lilac
        case .sadness: Theme.accent
        }
    }
}
