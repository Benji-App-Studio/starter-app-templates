import SwiftUI

/// The four soft colours behind Biscuit on tiles and pages: a wall and the floor he stands on. Text sits
/// on the card under the picture, in the ordinary ink.
enum TileTint: CaseIterable {
    case peach, mint, butter, sky

    var wall: Color {
        switch self {
        case .peach: Color(light: 0xFBE3D6, dark: 0x3B261D)
        case .mint: Color(light: 0xDDF1E7, dark: 0x1D352C)
        case .butter: Color(light: 0xFBEBCB, dark: 0x382C1B)
        case .sky: Color(light: 0xDFEBF6, dark: 0x1E2B38)
        }
    }

    var floor: Color {
        switch self {
        case .peach: Color(light: 0xF5CBB5, dark: 0x4F3225)
        case .mint: Color(light: 0xBCE0CF, dark: 0x27473B)
        case .butter: Color(light: 0xF3D9A4, dark: 0x4B3A22)
        case .sky: Color(light: 0xC2D8EC, dark: 0x283A4C)
        }
    }

    /// The tint for a place in a list. Neighbours on a rail or in a grid never share one.
    static func at(_ index: Int) -> TileTint { allCases[index % allCases.count] }

    static func of(_ course: Course) -> TileTint { at(Library.courses.firstIndex { $0.id == course.id } ?? 0) }
    static func of(_ command: Command) -> TileTint { at(Library.commands.firstIndex { $0.id == command.id } ?? 0) }
    static func of(_ article: Article) -> TileTint { at((Library.articles.firstIndex { $0.id == article.id } ?? 0) + 1) }
}
