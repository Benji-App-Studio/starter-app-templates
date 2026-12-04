import Foundation

/// The cup a drink is drawn in. Every cup is drawn in code (`CupDrawing`), tinted with the drink's colour.
enum CupStyle: String, CaseIterable, Identifiable, Sendable {
    case glass, tall, mug, teacup, takeaway, bottle, can, stemmed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .glass: "Glass"
        case .tall: "Tall glass"
        case .mug: "Mug"
        case .teacup: "Teacup"
        case .takeaway: "Takeaway cup"
        case .bottle: "Bottle"
        case .can: "Can"
        case .stemmed: "Stemmed glass"
        }
    }

    /// How much the big cup on the add-drink sheet holds when full, for a drink whose usual size is `sizeMl`.
    func capacityMl(forSize sizeMl: Int) -> Int {
        let base = self == .bottle ? max(sizeMl, 500) : sizeMl * 3 / 2
        let rounded = (base + 49) / 50 * 50
        return min(2000, max(300, rounded))
    }
}
