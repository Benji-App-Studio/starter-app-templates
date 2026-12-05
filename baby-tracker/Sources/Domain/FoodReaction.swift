import Foundation

enum FoodReaction: String, Choice {
    case loved, liked, disliked
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .loved: "heart.fill"
        case .liked: "hand.thumbsup"
        case .disliked: "hand.thumbsdown"
        }
    }
}
