import SwiftUI

/// One logged thing on the nest: where it starts, and how far round it goes when it lasted.
struct Twig: Identifiable {
    let id: UUID
    let kind: LogKind
    let from: Angle
    let sweep: Angle

    /// The same entry always lies the same way; its id decides the tilt and the lane.
    var chance: Double { Double(id.uuid.0) / 255 }
}
