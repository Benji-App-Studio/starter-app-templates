import Foundation

/// The one card shown over the room, if any. The room never stacks cards: showing one replaces
/// the last.
enum RoomCard: Equatable {
    case gift
    case stopConfirm
    case result
    case tags
    case sounds
    case purchase(Ware)
    case notEnough(Ware)
    case editPet
    case paywall
    case upsell
    case proRequired
    case settings
    case credits
}
