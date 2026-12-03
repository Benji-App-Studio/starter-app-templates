import Foundation

/// The one card shown over the room, if any. The room never stacks cards: showing one replaces
/// the last.
enum RoomCard: Equatable {
    case stopConfirm
    case result
    case pickItem(RoomSlot)
    case purchase(String)
    case notEnough(String)
    case editPet
    case paywall
    case upsell
    case proRequired
    case settings
    case credits
}
