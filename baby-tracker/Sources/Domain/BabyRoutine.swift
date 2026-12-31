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
        case .bath: "icon-bath"
        case .tummyTime: "icon-tummy-time"
        case .story: "icon-story"
        case .walk: "icon-stroller"
        case .play: "icon-play"
        case .massage: "icon-massage"
        }
    }
}
