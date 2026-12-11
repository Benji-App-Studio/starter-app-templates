import SwiftUI

/// A card in Swift Match: a shape in a colour.
struct MatchCard: Equatable {
    static let shapes = ["circle.fill", "triangle.fill", "square.fill", "star.fill", "heart.fill", "diamond.fill"]
    static let shapeNames = ["circle", "triangle", "square", "star", "heart", "diamond"]
    static let colors: [Color] = [SkillCategory.speed.color, SkillCategory.maths.color, SkillCategory.logic.color]
    static let colorNames = ["red", "blue", "yellow"]

    let shape: Int
    let color: Int

    var symbol: String { Self.shapes[shape] }
    var tint: Color { Self.colors[color] }
    var label: String { "\(Self.colorNames[color]) \(Self.shapeNames[shape])" }
}
