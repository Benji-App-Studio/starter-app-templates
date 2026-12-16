import Foundation

enum FoodReaction: String, Choice {
    case loved, liked, disliked
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .loved: "reaction-loved"
        case .liked: "reaction-liked"
        case .disliked: "reaction-disliked"
        }
    }
}
