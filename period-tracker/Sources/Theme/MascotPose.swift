import Foundation

enum MascotPose: String, CaseIterable, Sendable {
    case welcome, calendar, cozy, sleep, cheer, bell, read, heart, think, gift, yoga, shield

    var assetName: String { "posy-\(rawValue)" }
}
