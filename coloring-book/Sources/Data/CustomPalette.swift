import Foundation
import SwiftData

/// A palette the person built in "New palette". Colors are stored as 0xRRGGBB values.
@Model
final class CustomPalette {
    var id: UUID
    var name: String
    var hexes: [Int]
    var createdAt: Date

    init(name: String, paints: [Paint], createdAt: Date = .now) {
        id = UUID()
        self.name = name
        hexes = paints.map { Int($0.hex) }
        self.createdAt = createdAt
    }

    var palette: ColorPalette {
        ColorPalette(
            id: "custom-\(id.uuidString)",
            name: name,
            paints: hexes.map { Paint(hex: UInt32($0)) },
            isCustom: true
        )
    }
}
