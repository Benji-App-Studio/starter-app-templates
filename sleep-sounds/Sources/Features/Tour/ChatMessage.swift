import Foundation

/// One bubble in Dozy's tour: Dozy's words on the left, the person's choice on the right.
struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let isFromPerson: Bool
}
