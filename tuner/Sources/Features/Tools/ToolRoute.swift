import Foundation

/// Screens pushed inside the Tools tab.
enum ToolRoute: Hashable {
    case metronome, chords, gameSets
    case gameSet(Int)
}
