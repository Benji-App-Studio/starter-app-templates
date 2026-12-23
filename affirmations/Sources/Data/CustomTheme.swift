import Foundation
import SwiftData

/// A theme the person made: two colors, a typeface and a text color.
@Model
final class CustomTheme {
    var id: UUID
    var name: String
    /// 0xRRGGBB.
    var topHex: Int
    var bottomHex: Int
    var fontRaw: String
    var lightText: Bool
    var uppercase: Bool
    var createdAt: Date

    init(name: String, topHex: Int, bottomHex: Int, fontRaw: String, lightText: Bool, uppercase: Bool, createdAt: Date = .now) {
        id = UUID()
        self.name = name
        self.topHex = topHex
        self.bottomHex = bottomHex
        self.fontRaw = fontRaw
        self.lightText = lightText
        self.uppercase = uppercase
        self.createdAt = createdAt
    }

    var cardTheme: CardTheme {
        CardTheme(
            id: "custom-\(id.uuidString)",
            name: name,
            background: .gradient([UInt32(topHex), UInt32(bottomHex)]),
            font: CardFont(rawValue: fontRaw) ?? .serif,
            lightText: lightText,
            uppercase: uppercase,
            isFree: true,
            tags: []
        )
    }
}
