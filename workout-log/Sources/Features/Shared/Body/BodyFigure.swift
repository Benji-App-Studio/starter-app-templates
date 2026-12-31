import SwiftUI

/// A body seen from one side: its outline and every muscle on it. There is a man and a woman, each from
/// the front and the back; the data sits in the `BodyFigure+…` files.
nonisolated struct BodyFigure: Sendable {
    let size: CGSize
    let outline: Path
    let parts: [BodyPart]

    init(width: CGFloat, height: CGFloat, outline: String, parts: [BodyPart]) {
        size = CGSize(width: width, height: height)
        self.outline = Path(svgCommands: outline)
        self.parts = parts
    }

    static func front(_ sex: Sex) -> BodyFigure { sex == .female ? femaleFront : maleFront }
    static func back(_ sex: Sex) -> BodyFigure { sex == .female ? femaleBack : maleBack }

    /// A square around one muscle group with some body to spare, for a close-up in a small tile.
    func closeUp(of muscle: MuscleGroup) -> CGRect {
        let muscles = parts.filter { $0.region == .muscle(muscle) }.map(\.bounds)
        guard let first = muscles.first else { return CGRect(origin: .zero, size: size) }
        let box = muscles.dropFirst().reduce(first) { $0.union($1) }
        let side = min(max(box.width, box.height) * 1.1, size.width)
        return CGRect(x: box.midX - side / 2, y: box.midY - side / 2, width: side, height: side)
    }
}
