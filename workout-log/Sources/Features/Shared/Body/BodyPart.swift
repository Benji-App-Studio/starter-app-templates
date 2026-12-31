import SwiftUI

/// One drawn piece of a body figure, in the figure's own units.
nonisolated struct BodyPart: Sendable {
    let region: BodyRegion
    let path: Path
    let bounds: CGRect

    init(_ region: BodyRegion, _ commands: String) {
        self.region = region
        path = Path(svgCommands: commands)
        bounds = path.boundingRect
    }
}
