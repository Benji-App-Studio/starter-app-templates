import Foundation

enum BabyRoutine: String, Choice {
    case bath, tummyTime, story, walk, play, massage
    var title: String {
        switch self {
        case .bath: "Bath"
        case .tummyTime: "Tummy time"
        case .story: "Story"
        case .walk: "Walk"
        case .play: "Play"
        case .massage: "Massage"
        }
    }
    var icon: String {
        switch self {
        case .bath: "bathtub"
        case .tummyTime: "figure.core.training"
        case .story: "book"
        case .walk: "stroller"
        case .play: "teddybear"
        case .massage: "hand.raised"
        }
    }
}
