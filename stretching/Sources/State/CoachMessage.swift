import Foundation

/// One thing Noa says in the chat: a line, a line with a bold headline, or one of her illustrations.
enum CoachMessage: Hashable {
    case text(String)
    case fact(String, String)
    case art(String)
}
