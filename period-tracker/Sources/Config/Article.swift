import SwiftUI

/// A short story-style read: a title slide, then fact slides, then "Was it helpful?".
struct Article: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let topic: SelfCareTopic
    /// The section it sits in on Self Care, e.g. "Period 101".
    let section: String
    let pose: MascotPose
    /// Tile colour, 0xRRGGBB for light and dark.
    let tint: UInt32
    let tintDark: UInt32
    let slides: [String]
    /// Phases it is most useful in; Today shows these first.
    var phases: [CyclePhase] = []

    var color: Color { Color(light: tint, dark: tintDark) }
}
