import Foundation

nonisolated enum MascotPose: String, CaseIterable, Sendable {
    case welcome, clipboard, avatar, bell, desk, chart, reading, cheer, gift, sleep, trophy, party

    var assetName: String { "quill-\(rawValue)" }
}
