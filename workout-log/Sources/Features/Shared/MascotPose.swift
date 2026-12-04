import Foundation

/// Kip, the red panda, in the poses the art catalog has. The raw value is the asset name.
enum MascotPose: String, CaseIterable, Sendable {
    case wave = "kip-wave"
    case talk = "kip-talk"
    case cheer = "kip-cheer"
    case lift = "kip-lift"
    case thumbs = "kip-thumbs"
    case think = "kip-think"
    case flex = "kip-flex"
    case rest = "kip-rest"
    case face = "kip-face"
}
