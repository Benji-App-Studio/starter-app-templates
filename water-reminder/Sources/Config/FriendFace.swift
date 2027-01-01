import CoreGraphics

/// Where the open eyes of a friend are in its picture, so it can blink and smile. Friends with closed or covered eyes
/// have none. All numbers are parts of the picture's width and height.
struct FriendFace: Sendable {
    let eyes: [CGPoint]
    /// The colour of the skin over the eyes, 0xRRGGBB.
    let lid: UInt32

    static func of(_ id: String) -> FriendFace? { all[id] }

    private static func pair(_ left: CGFloat, _ right: CGFloat, _ y: CGFloat, _ lid: UInt32) -> FriendFace {
        FriendFace(eyes: [CGPoint(x: left, y: y), CGPoint(x: right, y: y)], lid: lid)
    }

    private static let all: [String: FriendFace] = [
        "pip": pair(0.414, 0.702, 0.215, 0xDB9152), "penguin": pair(0.353, 0.644, 0.397, 0xFDFDFD),
        "frog": pair(0.305, 0.697, 0.256, 0x80BC65), "duckling": pair(0.336, 0.665, 0.263, 0xFDD560),
        "axolotl": pair(0.368, 0.65, 0.246, 0xFECBD0), "seal": pair(0.365, 0.632, 0.171, 0x979FAA),
        "turtle": pair(0.351, 0.645, 0.216, 0xA1BB5B), "capybara": pair(0.298, 0.701, 0.262, 0xC28557),
        "flamingo": FriendFace(eyes: [CGPoint(x: 0.352, y: 0.188)], lid: 0xF58FA9),
        "beaver": pair(0.299, 0.566, 0.212, 0xB2784E), "finch": pair(0.35, 0.651, 0.249, 0x9782AD),
        "monkey": pair(0.348, 0.652, 0.295, 0xEEAE83), "badger": pair(0.331, 0.667, 0.218, 0xC2C9D2),
        "bear": pair(0.346, 0.654, 0.218, 0xC7966C), "fox": pair(0.273, 0.547, 0.312, 0xF68739),
        "moose": pair(0.343, 0.613, 0.318, 0xA86943),
    ]
}
